// Sheath negative (plate cutout) for the "thick thin" preset in void_switch.json
// (3x1mm magnets, STEM_TOLERANCE 0.07, SHEATH_TOLERANCE 0.15, BODY_HEIGHT auto = 6.3).
//
// Two flavours:
//   LEDGE = false : Riskable's 2.0 negative as-is. A straight through-hole with a
//                   0.25mm rib on the groove side; the sheath's bottom clip snaps
//                   onto that rib and the angled side pips are friction only.
//                   Pure prism -> one DXF is enough.
//   LEDGE = true  : Same hole + rib, plus the AHEK-95 style undercut: a 0.5mm top
//                   skin (COVER_THICKNESS) with a wider pocket beneath it on the two
//                   pip faces so the side pips snap under the skin. Needs two DXFs
//                   (top skin profile and undercut profile) or the 3MF body.
//
// PROFILE: 0 = 3D body, 1 = 2D slice through the top skin, 2 = 2D slice through the undercut.
//   openscad -o ../fusion/thick_thin_sheath_negative.dxf -D PROFILE=1 sheath_negative_thick_thin.scad
//   openscad -o ../fusion/thick_thin_sheath_negative_ledge_top.dxf   -D LEDGE=true -D PROFILE=1 sheath_negative_thick_thin.scad
//   openscad -o ../fusion/thick_thin_sheath_negative_ledge_under.dxf -D LEDGE=true -D PROFILE=2 sheath_negative_thick_thin.scad
//   openscad -o ../fusion/thick_thin_sheath_negative_ledge.3mf       -D LEDGE=true sheath_negative_thick_thin.scad
//
// The origin is the center of the Cherry cross, so place it at each key center.
// Z is centered: top of plate at +body_height/2, bottom at -body_height/2.
// The plate must be body_height (6.3mm) thick where the sheath snaps in.

use <sheath_negative.scad>

LEDGE = false;
PROFILE = 0; // [0:3D, 1:top skin slice, 2:undercut slice]

magnet_diameter = 3;          // BODY_MAGNET_DIAMETER
magnet_wall_thickness = 0.5;  // MAGNET_WALL_THICKNESS
body_height = 6.3;            // BODY_HEIGHT as echoed by void_switch.scad (cover 0.5 + sheath 0.2 + travel 2 + top magnet 1 + stem magnet 1 + walls 1 + tol 0.1 + void 0.5)
stem_diameter = 5.35;         // STEM_DIAMETER
sheath_length = 0.2;          // SHEATH_LENGTH
sheath_tolerance = 0.15;      // SHEATH_TOLERANCE
stem_tolerance = 0.07;        // STEM_TOLERANCE
sheath_clip_width = 1.5;      // SHEATH_BOTTOM_CLIP_WIDTH (width of the groove/rib)

// Ledge (undercut) parameters, same values the AHEK-95 plate used:
top_thickness = 0.5;          // COVER_THICKNESS: the skin the pips snap under
clip_height = 0.5;            // SHEATH_CLIP_HEIGHT: how far the side pips stick out
clip_tolerance = 0.25;        // extra room per pip beyond clip_height

// Mirrors the geometry inside void_sheath_negative() so the pocket lines up with the hole
sheath_wall_thickness = 1.2;  // SHEATH_WALL_THICKNESS
sheath_width = stem_diameter+sheath_wall_thickness*2;
sheath_height = sheath_width;
center_adjust = (sheath_height/2-sheath_wall_thickness*1.5)*1.45+stem_tolerance*1.5;

module hole_frame() rotate([0,0,45]) translate([-(sheath_height+sheath_tolerance*2)/2+center_adjust,0,0]) children();

module neg() void_sheath_negative(magnet_diameter, magnet_wall_thickness, body_height, stem_diameter, sheath_length, sheath_tolerance, stem_tolerance, sheath_clip_width);

// Wider pocket on the two pip faces, from the underside up to the top skin, rib kept
module pip_pocket() {
    pocket_h = body_height-top_thickness;
    hole_frame() translate([0,0,-top_thickness/2]) difference() {
        cube([
            sheath_height+sheath_tolerance*2,
            sheath_width+sheath_tolerance*2+clip_height*2+clip_tolerance*2,
            pocket_h+0.1], center=true);
        translate([sheath_height/2,0,0])
            cube([top_thickness, sheath_clip_width-sheath_tolerance*2, body_height*2], center=true);
    }
}

module cutter() { neg(); if (LEDGE) pip_pocket(); }

if (PROFILE == 1)      projection(cut=true) translate([0,0,-(body_height/2-top_thickness/2)]) cutter();
else if (PROFILE == 2) projection(cut=true) cutter();
else                   cutter();
