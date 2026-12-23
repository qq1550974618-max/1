extends RefCounted
const FACE=preload("res://type/vesper.ttf")
func type_at(u,p,s,size,color,spacing=0.):
	if spacing==0.:
		var w=FACE.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		u.draw_string(FACE,p-Vector2(w*.5,0),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
		return
	var width=spacing*(s.length()-1)
	for ch in s:width+=FACE.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var cur=p-Vector2(width*.5,0.)
	for ch in s:
		u.draw_string(FACE,cur,ch,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
		cur.x+=FACE.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x+spacing

func crescent(u,p,r,col):
	# Two continuous arcs leave the nave visible through the cutout.
	var points=PackedVector2Array()
	for j in 50:
		points.append(p+Vector2.RIGHT.rotated(-1.245-j/49.*3.793)*r)
	for j in 40:
		points.append(p+(Vector2(.581,0)+Vector2.RIGHT.rotated(-4.445+j/39.*2.609)*.982)*r)
	u.draw_colored_polygon(points,col)
	u.star(p+Vector2(r*.542,-r*.16),r*.416,u.cream,.173+u.st*.059)

