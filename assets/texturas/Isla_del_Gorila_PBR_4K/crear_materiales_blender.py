"""Blender: Run Script while all PNG files are alongside this file.
Creates material datablocks; does not assign them to character meshes.
Procedural artist-direction PBR; bump should be tuned at actual object UV scale.
"""
import bpy
from pathlib import Path
ROOT = Path(__file__).resolve().parent
regular = ('musculosa_bordo','camisa_oliva','cargo_sarga','cuero_botas',
           'suela_goma','cuero_cinturon','cuero_guantes','lona_mochila',
           'cinta_nylon','metal_gastado','malla_guante','acero_hoja','cuero_reloj')
overlays = ('barro_seco','polvo','manchas_suciedad')
def tex(nodes, filename, noncolor=False):
    n=nodes.new('ShaderNodeTexImage'); n.label=filename
    n.image=bpy.data.images.load(str(ROOT/filename), check_existing=True)
    n.extension='REPEAT'
    if noncolor: n.image.colorspace_settings.name='Non-Color'
    return n

def create(name):
    mat=bpy.data.materials.get('ISLA_'+name) or bpy.data.materials.new('ISLA_'+name)
    mat.use_nodes=True
    nodes=mat.node_tree.nodes; nodes.clear(); links=mat.node_tree.links
    output=nodes.new('ShaderNodeOutputMaterial');output.location=(730,140)
    shader=nodes.new('ShaderNodeBsdfPrincipled');shader.location=(440,140)
    links.new(shader.outputs['BSDF'],output.inputs['Surface'])
    color=tex(nodes, name+'_diff.png');color.location=(-650,250)
    links.new(color.outputs['Color'],shader.inputs['Base Color'])
    rough_path=ROOT/(name+'_rough.png')
    if rough_path.exists():
        rough=tex(nodes,rough_path.name,True);rough.location=(-650,-20)
        links.new(rough.outputs['Color'],shader.inputs['Roughness'])
    metal_path=ROOT/(name+'_metal.png')
    if metal_path.exists():
        metal=tex(nodes,metal_path.name,True);metal.location=(-650,-280)
        links.new(metal.outputs['Color'],shader.inputs['Metallic'])
    height_path=ROOT/(name+'_height.png')
    if height_path.exists():
        height=tex(nodes,height_path.name,True);height.location=(-650,-550)
        bump=nodes.new('ShaderNodeBump');bump.location=(165,-215)
        bump.inputs['Strength'].default_value=.18 if name!='suela_goma' else .5
        bump.inputs['Distance'].default_value=.003 if name!='suela_goma' else .008
        links.new(height.outputs['Color'],bump.inputs['Height'])
        links.new(bump.outputs['Normal'],shader.inputs['Normal'])
    mask_path=ROOT/(name+'_mask.png')
    if mask_path.exists():
        mask=tex(nodes,mask_path.name,True);mask.location=(-650,-280)
        links.new(mask.outputs['Color'],shader.inputs['Alpha'])
    if name=='pelo_castano':
        alpha=tex(nodes,'pelo_castano_alpha.png',True);alpha.location=(-650,-300)
        links.new(alpha.outputs['Color'],shader.inputs['Alpha'])
        shader.inputs['Roughness'].default_value=.74
    if name in overlays or name=='pelo_castano':
        try: mat.surface_render_method='DITHERED'
        except Exception:
            try: mat.blend_method='HASHED'
            except Exception: pass
    return mat
for name in regular+overlays+('pelo_castano',):
    create(name)
print('Created',len(regular)+len(overlays)+1,'ISLA_* materials. Assign them to your UV-mapped meshes.')
