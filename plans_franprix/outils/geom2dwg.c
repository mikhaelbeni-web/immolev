/* Ecrit un DWG R2000 a partir d'un fichier texte de geometrie.
   L <nom> <aci>                         : calque
   P <idx_calque> <aci> <ferme> <n> x y ... : polyligne
   H <idx_calque> <aci> <nb_contours>    : hachure pleine, suivie de
     <n> x y ...                         : un contour ferme par ligne     */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dwg.h>
#include <dwg_api.h>

#define MAXL 512
static Dwg_Data *dwg;
static Dwg_Object_BLOCK_HEADER *hdr;
static unsigned long lay_h[MAXL];
static int nlay = 0;

static void style (void *ent, int lay, int aci)
{
  int er; Dwg_Object *o = dwg_obj_generic_to_object (ent, &er);
  Dwg_Object_Entity *e = o->tio.entity;
  e->layer = dwg_add_handleref (dwg, 5, lay_h[lay], NULL);
  e->color.index = aci;
  e->color.method = 0xc2;
}

static dwg_point_2d *read_pts (FILE *f, int *n)
{
  dwg_point_2d *p;
  if (fscanf (f, "%d", n) != 1 || *n < 1) return NULL;
  p = malloc (sizeof (dwg_point_2d) * *n);
  for (int i = 0; i < *n; i++)
    if (fscanf (f, "%lf %lf", &p[i].x, &p[i].y) != 2) { free (p); return NULL; }
  return p;
}

int main (int argc, char **argv)
{
  FILE *f = fopen (argv[1], "r");
  char tag[4];
  int err;
  long np = 0, nh = 0;
  if (!f) return 1;
  dwg = dwg_new_Document (R_2000, 0, 0);
  dwg->header_vars.INSUNITS = 6;   /* metres */
  /* pre-allocation : evite toute realloc du tableau d'objets (pointeurs stables) */
  {
    unsigned cap = 600000;
    dwg->object = realloc (dwg->object, cap * sizeof (Dwg_Object));
    dwg->num_alloced_objects = cap;
    dwg->dirty_refs = 1;
    for (unsigned i = 0; i < dwg->num_objects; i++)
      dwg->object[i].parent = dwg;
  }
  hdr = dwg_model_space_object (dwg)->tio.object->tio.BLOCK_HEADER;
  while (fscanf (f, "%3s", tag) == 1)
    {
      if (tag[0] == 'L')
        {
          char name[256]; int aci;
          fscanf (f, "%255s %d", name, &aci);
          Dwg_Object_LAYER *l = dwg_add_LAYER (dwg, name);
          l->color.index = aci;
          l->color.method = 0xc2;
          lay_h[nlay++] = dwg_obj_generic_to_object (l, &err)->handle.value;
        }
      else if (tag[0] == 'P')
        {
          int lay, aci, closed, n;
          fscanf (f, "%d %d %d", &lay, &aci, &closed);
          dwg_point_2d *p = read_pts (f, &n);
          if (!p) return 2;
          Dwg_Entity_LWPOLYLINE *pl = dwg_add_LWPOLYLINE (hdr, n, p);
          if (closed) pl->flag |= 512;
          style (pl, lay, aci);
          free (p); np++;
        }
      else if (tag[0] == 'H')
        {
          /* hachure pleine : contours ecrits directement (pas d'objets
             de contour separes, pour limiter le nombre d'objets) */
          int lay, aci, k, n;
          const Dwg_Object *dummy[1] = { NULL };
          fscanf (f, "%d %d %d", &lay, &aci, &k);
          Dwg_Entity_HATCH *h = dwg_add_HATCH (hdr, 1, "SOLID", 0, 0, dummy);
          if (!h) return 4;
          free (h->paths);
          h->num_paths = k;
          h->paths = calloc (k, sizeof (Dwg_HATCH_Path));
          for (int i = 0; i < k; i++)
            {
              dwg_point_2d *p = read_pts (f, &n);
              if (!p) return 3;
              Dwg_HATCH_Path *pa = &h->paths[i];
              pa->parent = h;
              pa->flag = 2;
              pa->closed = 1;
              pa->bulges_present = 0;
              pa->num_segs_or_paths = n;
              pa->polyline_paths = calloc (n, sizeof (Dwg_HATCH_PolylinePath));
              for (int j = 0; j < n; j++)
                {
                  pa->polyline_paths[j].parent = pa;
                  pa->polyline_paths[j].point.x = p[j].x;
                  pa->polyline_paths[j].point.y = p[j].y;
                }
              free (p);
            }
          style (h, lay, aci);
          nh++;
        }
    }
  fclose (f);
  err = dwg_write_file (argv[2], dwg);
  fprintf (stderr, "polylignes %ld hachures %ld calques %d -> err %d\n", np, nh, nlay, err);
  return err >= DWG_ERR_CRITICAL;
}
