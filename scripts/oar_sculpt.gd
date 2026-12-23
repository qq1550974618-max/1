extends RefCounted
# The knight is assembled in the animated joints' rest spaces. The same mesh is used
# in the courtyard, both cinematic shots and the second phase.
const F=preload("res://scripts/forge.gd")
const PALETTE={
 "mail":["11101d",.02],"black":["1d1b2a",.04],"blue":["273048",.06],
 "dome":["3f4153",.152],"plate":["3d3e52",.113],"crown":["545775",.118],"steel":["686c89",.125],"flank":["27293c",.13],
 "edge":["9c9cb4",.189],"nick":["dcd3d0",.196],"iron":["332938",.198],
 "bronze":["674538",.221],"gilt":["af8059",.23],"gold":["e3bf83",.237],"silver":["b6acba",.205],
 "core":["ff992d",.31],"ember":["f6223c",.318],"white":["ffe3bc",.329],
 "venom":["ae0729",.34],"eye":["d33823",.353],
 "lining":["3e102b",.423],"red":["971537",.436],"dye":["6e102b",.44],"wine":["ca2b46",.453],
 "silk":["ad193a",.46],"hide":["301b24",.532],"buckle":["573640",.542],
 "blade":["201724",.565],"fuller":["100e1c",.595],"bright":["ec3443",.617]
}
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
var vtx=PackedVector3Array()
var ns=PackedVector3Array()
var uv=PackedVector2Array()
var cols=PackedColorArray()
var indices=PackedInt32Array()
var coat
var materials={}
var balls={}
var joints={}
var pivot
func _init(material):
	coat=material
	for k in PALETTE:
		var c=Color(PALETTE[k][0]);c.a=PALETTE[k][1]
		materials[k]=c

func start(host,label):
	var o=F.joint(host)
	o.name=label
	pivot=o
	joints[label]=o
	return o

func take(mesh,pigment,v=Vector3.ZERO,angles=Vector3.ZERO,size=Vector3.ONE):
	var basis=Basis.from_euler(angles).scaled_local(size)
	var it=basis.inverse().transposed()
	var a=mesh.surface_get_arrays(0)
	var first=vtx.size()
	var paint=materials[pigment]
	for i in a[0].size():
		vtx.append(v+basis*a[0][i])
		ns.append((it*a[1][i]).normalized())
		uv.append(a[4][i])
		cols.append(paint)
	for i in a[12]:indices.append(i+first)

func end():
	if vtx.size()==0:return
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[0]=vtx;data[1]=ns;data[3]=cols;data[4]=uv;data[12]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var art=F.put(pivot,mesh,coat)
	# Avoid downloading any mesh buffer during the last blow.
	var cinders=PackedVector3Array()
	var count=clampi(int(sqrt(vtx.size())*.373),9,35)
	for j in count:
		var sample=int(vtx.size()*fposmod(j*.618034+.007,1.))
		cinders.append(vtx[sample])
	pivot.set_meta("cinders",cinders)
	var panels=["Arm","Vambrace","Cuirass","Greave","Sallet","Fauld","Shoulder","Thigh"]
	for j in panels.size():
		if String(pivot.name).begins_with(panels[j]):
			art.set_instance_shader_parameter("plate_part",float(j+1))
			break
	if pivot.name.begins_with("Vambrace") or pivot.name.begins_with("Grip"):art.set_instance_shader_parameter("brace",1.)
	if pivot.name.begins_with("Cloak"):art.set_instance_shader_parameter("fabric",1.)
	if pivot.name=="Eidolon":art.set_instance_shader_parameter("brace",.42)
	if pivot.name in ["Plume","PlumeTail"]:art.set_instance_shader_parameter("locks",1.)
	vtx=PackedVector3Array();ns=PackedVector3Array();cols=PackedColorArray();uv=PackedVector2Array();indices=PackedInt32Array()

func ball(v,d,col,a=Vector3.ZERO,n=14):
	if not balls.has(n):
		var m=SphereMesh.new()
		m.rings=maxi(4,n/2);m.radial_segments=n
		balls[n]=m
	take(balls[n],col,v,a,d)
func lat(rows,col,n=24,f=0,m=.0,v=Vector3.ZERO,r=Vector3.ZERO):
	take(F.lathe(rows,n,f,m),col,v,r)
func arc(v,r,w,col,angles=Vector3.ZERO,scale=Vector3.ONE):
	var ring=TorusMesh.new()
	ring.inner_radius=r-w;ring.outer_radius=r+w
	ring.rings=24;ring.ring_segments=7
	take(ring,col,v,angles,scale)
func tube(a,b,r,s,col,n=10):
	var axis=(b-a).normalized()
	var right=axis.cross(Vector3.FORWARD)
	if right.length_squared()<.000001:right=axis.cross(Vector3.RIGHT)
	right=right.normalized()
	var m=CylinderMesh.new()
	m.radial_segments=n;m.height=a.distance_to(b);m.bottom_radius=r;m.top_radius=s
	take(m,col,(a+b)*.5,Basis(right,axis,right.cross(axis)).get_euler())

# Continuous swept elliptical rings, radius and width scripted along the spline.
func lock(pts,widths,col,depth=.65,n=8,res=3,axis=Vector3.BACK):
	var last_right=Vector3.ZERO
	var count=(pts.size()-1)*res
	for j in count+1:
		var u=clampf(float(j)/res,.0,pts.size()-1.-.00001)
		var k=int(u)
		var f=u-k
		var a=pts[maxi(0,k-1)]
		var b=pts[k]
		var c=pts[k+1]
		var d=pts[mini(k+2,pts.size()-1)]
		var m=b.cubic_interpolate(c,a,d,f)
		var tangent=(b.cubic_interpolate(c,a,d,f+.003)-m).normalized()
		var right=tangent.cross(axis)
		if right.length_squared()<.003:right=tangent.cross(Vector3.RIGHT)
		right=right.normalized()
		if last_right.dot(right)<.0:right=-right
		last_right=right
		var front=right.cross(tangent)
		var w=maxf(.0008,lerpf(widths[k],widths[k+1],f))
		for i in n:
			var angle=TAU*i/n
			var q=vtx.size()
			vtx.append(m+(right*cos(angle)+front*depth*sin(angle))*w)
			ns.append((right*cos(angle)+front*sin(angle)/depth).normalized())
			uv.append(Vector2(float(i)/n,float(j)/count))
			cols.append(materials[col])
			if j>0:
				var r=q+1 if i+1<n else q-n+1
				indices.append_array(PackedInt32Array([q-n,q,r-n,r-n,q,r]))

# One shared normal per vertex, derived from both actual surface tangents.
# This includes the taper of pointed feathers, rolled cuffs and greaves.
func rolled(first,n,rings,col):
	var paint=materials[col]
	for j in rings:
		var row=first+j*n
		var previous=row-n if j else row
		var following=row+n if j<rings-1 else row
		for i in n:
			var a=(i+1)%n
			var along=vtx[following+i]-vtx[previous+i]
			var across=vtx[row+a]-vtx[row+(i+n-1)%n]
			var normal=across.cross(along).normalized()
			if normal.length_squared()<.1:normal=ns[row+i-n] if j else Y
			ns.append(normal)
			uv.append(Vector2(float(i)/n,float(j)/(rings-1)))
			cols.append(paint)
			if j:
				indices.append(previous+i);indices.append(row+i);indices.append(previous+a)
				indices.append(previous+a);indices.append(row+i);indices.append(row+a)

# Sections along local +Z: station, vertical centre, half width, half height.
# The optional rotation lets the same profile construction follow a limb.
func loft(rows,col,at=Vector3.ZERO,orient=Basis.IDENTITY,n=20,res=3,squareness=1.):
	var first=vtx.size()
	var count=(rows.size()-1)*res
	var points=[]
	for row in rows:points.append(Vector4(row[0],row[1],row[2],row[3]))
	var ring=PackedVector2Array()
	for i in n:
		var a=TAU*i/n
		ring.append(Vector2(signf(cos(a))*pow(absf(cos(a)),squareness),signf(sin(a))*pow(absf(sin(a)),squareness)))
	for j in count+1:
		var k=mini(j/res,points.size()-2)
		var f=float(j-k*res)/res
		var b=points[k];var c=points[k+1]
		var q=b.cubic_interpolate(c,points[maxi(0,k-1)],points[mini(k+2,points.size()-1)],f)
		q.x=lerpf(b.x,c.x,f)
		q.z=clampf(q.z,minf(b.z,c.z),maxf(b.z,c.z))
		q.w=clampf(q.w,minf(b.w,c.w),maxf(b.w,c.w))
		for a in ring:vtx.append(at+orient*Vector3(q.z*a.x,q.y+q.w*a.y,q.x))
	rolled(first,n,count+1,col)

# Cambered, solid vanes. Width and thickness have separate profiles;
# a convex leading edge blends into a thinner, recessed trailing edge.
func vane(pts,widths,heights,col,axis=Vector3.UP,camber=.12,n=12,res=4):
	var first=vtx.size()
	var count=(pts.size()-1)*res
	var last=Vector3.ZERO
	var samples=[]
	for i in pts.size():samples.append(Vector2(widths[i],heights[i]))
	for j in count+1:
		var k=mini(j/res,pts.size()-2)
		var f=float(j-k*res)/res
		var lo=maxi(0,k-1);var hi=mini(pts.size()-1,k+2)
		var a=pts[lo];var b=pts[k];var c=pts[k+1];var d=pts[hi]
		var m=b.cubic_interpolate(c,a,d,f)
		var tangent=(b.cubic_interpolate(c,a,d,f+.006)-b.cubic_interpolate(c,a,d,f-.006)).normalized()
		var right=axis.cross(tangent)
		if right.length_squared()<.0008:right=last.slide(tangent) if j else (X if absf(tangent.x)<.9 else Z).cross(tangent)
		right=right.normalized()
		if last.dot(right)<0.:right=-right
		last=right
		var up=tangent.cross(right)
		var q=samples[k].cubic_interpolate(samples[k+1],samples[lo],samples[hi],f)
		for i in n:
			var h=cos(TAU*i/n)
			var y=maxf(.0006,q.y)*sin(TAU*i/n)-camber*h*h*q.x
			vtx.append(m+right*h*maxf(.0008,q.x)+up*y)
	rolled(first,n,count+1,col)

func bead(v,sz,col):
	ball(v,sz,"bronze",Vector3.ZERO,10)
	ball(v+Vector3(0,0,.012),sz*Vector3(.81,.81,1.),col,Vector3.ZERO,12)
	ball(v+sz*Vector3(-.147,.18,.45)+Vector3(0,0,.014),sz*.178,"white",Vector3.ZERO,8)



# A hard ridge down the centre and a bevel facing the light distinguish each plate.
func facet(a,b,c,pigment):
	var n=(b-a).cross(c-a)
	if n.length_squared()<.000000001:return
	n=n.normalized()
	var paint=materials[pigment]
	var base=vtx.size()
	for p in [a,b,c]:
		vtx.append(p)
		ns.append(n)
		uv.append(Vector2(p.x+p.z,p.y))
		cols.append(paint)
	indices.append_array(PackedInt32Array([base,base+1,base+2]))
func panel(a,b,c,d,col):
	facet(a,b,c,col);facet(c,d,a,col)
func span(a,b,c,d,w,col):
	lock([a,b,c,d],[w,.85*w,.59*w,w*.19],col,.76,6,3)
func pin(v,s,col):
	ball(v,s*Vector3(1.,1.,.62),col,Vector3.ZERO,8)
func lozenge(o,x,y,z,paint):
	for sx in [-1.,1.]:
		for sy in [-1.,1.]:
			facet(o+X*x*sx,o+Y*y*sy,o+Z*z,paint)

# A single, swept sallet. The eyebrow and both temple plates follow the
# skull; no detached ears, horns or straight prongs above the crown.
# A continuous plate from sampled cross sections. Adjacent sections share
# their normal even where the surface turns down into a rolled edge.
func press(width,sections,shades,point):
	var first=vtx.size()
	var stride=width+1
	for row in sections:
		for i in stride:
			var u=float(i)/width
			vtx.append(point.call(u,row))
			uv.append(Vector2(u,row))
	var finish=first+stride*(sections.size()-1)
	for j in sections.size():
		var row=first+j*stride
		var paint=materials[shades[j] if shades is Array else shades]
		for i in stride:
			var a=row+i
			var span=vtx[mini(a+1,row+width)]-vtx[maxi(a-1,row)]
			if (i==0 or i==width) and vtx[row].is_equal_approx(vtx[row+width]):
				span=vtx[row+1]-vtx[row+width-1]
			var across=vtx[mini(finish,row+stride)+i]-vtx[maxi(first,row-stride)+i]
			var norm=span.cross(across).normalized()
			ns.append(norm if norm.length_squared()>.4 else Z)
			cols.append(paint)
			if j and i:
				indices.append_array(PackedInt32Array([a-stride-1,a-1,a-stride,a-stride,a-1,a]))

func embossed(a,b,c,d,col,depth):
	var panel_axis=(b-a).cross(d-a).normalized()
	if panel_axis.z<0.:panel_axis=-panel_axis
	press(7,[.0,.166,.333,.5,.667,.834,1.],col,func(u,t):
		var surface=a.lerp(b,u).lerp(d.lerp(c,u),t)
		return surface+panel_axis*depth*sin(u*PI)*sin(t*PI)
	)

func tassets(side):
	# These small guards are secured to the cuisses. Their pivots now
	# follow the hip sockets as the front knee rises and the pelvis turns.
	for j in 3:
		press(26,[.0,.179,.386,.63,.782,.84,.884,.912,.954,1.],["black","flank","plate","plate","plate","crown","edge","steel","flank","mail"],func(u,v):
			var a=lerpf(-1.389,1.271,u)
			var facing=cos(a)
			var width=.236+.004*j+.008*sin(PI*v)+.011*v-.019*smoothstep(.922,1.,v)
			var y=-.022+.076*j+.118*v+.083*facing*facing+.012*sin(a)
			var shell=Vector3(facing*side*width,y,sin(a)*width)
			return shell
		)
		for k in [-1.,1.]:
			var a=k*.833
			var stud=Vector3(cos(a)*side*.246,.087+.076*j,sin(a)*.246)
			ball(stud,.026*Vector3.ONE,"iron",Vector3.ZERO,9)
			ball(stud+Vector3(cos(a)*side*.008,.0,sin(a)*.008),.017*Vector3.ONE,"bronze",Vector3.ZERO,10)

func forged_cap(a,t):
	# Crown, break of slope, turned hem and its underside in shoulder space.
	var span=[.0,.132,.318,.566,.744,.833,.883,.914,.939,.972,1.]
	var radii=[.009,.106,.221,.294,.315,.327,.334,.341,.337,.312,.275]
	var heights=[-.337,-.314,-.252,-.155,-.081,-.044,-.025,-.017,-.006,.004,-.001]
	var j=0
	while j<span.size()-2 and t>span[j+1]:j+=1
	var u=inverse_lerp(span[j],span[j+1],t)
	var r=lerpf(radii[j],radii[j+1],u)*.963
	var drop=lerpf(heights[j],heights[j+1],u)
	var base=sin(a)
	var forward=cos(a)
	var tip=pow(absf(forward),3.)
	# An elongated prow, four planished facets, no shoulder spikes.
	var edge=.027*tip+.019*absf(base*forward)
	var y=drop+t*(.051+.061*tip-.043*base+.03*maxf(.0,forward))
	r+=edge*sin(PI*t*.86)
	return Vector3(base*r,y,forward*r*.99)

func pauldron():
	var cuts=[.0,.132,.318,.566,.744,.833,.883,.914,.939,.972,1.]
	var dye=["dome","dome","dome","dome","dome","plate","crown","edge","steel","flank","mail"]
	press(48,cuts,dye,func(u,v):return forged_cap(TAU*u,v))
	# A shallow second shield sits proud of the base. Two folds meet at
	# its ridge. The inset shadow actually falls behind the rolled edge.
	for sign_x in [-1.,1.]:
		press(16,[.0,.107,.233,.431,.674,.799,.864,.892,.914,.964,1.],["crown","plate","plate","plate","plate","flank","plate","edge","steel","flank","black"],func(u,v):
			var a=sign_x*PI*u
			var seat=.68-.149*absf(sin(a))+.096*absf(cos(a))
			var t=lerpf(.016,seat,v)
			var offset=.024+.012*sin(v*PI)+.011*sin(PI*smoothstep(.823,.917,v))-.028*smoothstep(.917,.995,v)
			var outward=Vector3(sin(a)*v,-.76+v*.55,cos(a)*v).normalized()
			var flute=.019*pow(absf(cos(a)),6.)*sin(PI*v)
			return forged_cap(a,t)+outward*(offset+flute)
		)
	for j in range(5):
		var a=(j+.27)*TAU/5.
		var p=forged_cap(a,.746)
		ball(p,.028*Vector3.ONE,"iron",Vector3.ZERO,10)
		ball(p+.009*Vector3(sin(a),-.21,cos(a)),.017*Vector3.ONE,"bronze",Vector3.ZERO,10)

func arm_lames():
	for j in 3:
		var r=.229-.018*j
		var height=.017+j*.122
		press(32,[.0,.132,.314,.561,.716,.805,.854,.894,.935,.98,1.],["black","flank","plate","plate","plate","crown","crown","edge","steel","flank","mail"],func(u,v):
			var a=TAU*u
			var tip=pow(absf(cos(a)),3.)
			var y=height+.168*v+v*(.057*tip+.012*absf(sin(a)))
			var w=r-.036*(1.-v)+.012*sin(PI*v)+.004*tip-.028*smoothstep(.934,1.,v)
			return Vector3(sin(a)*w,y,cos(a)*(w+.007))
		)
		for k in [-1.,1.]:
			var p=Vector3(k*(r-.009),height+.112,.041)
			ball(p,Vector3(.026,.026,.026),"bronze",Vector3.ZERO,10)
			ball(p+X*k*.006,.017*Vector3.ONE,"steel",Vector3.ZERO,10)

func breast_lames():
	# Three overlapping leaves follow the taper of the ribs. The centre
	# changes plane twice, exposing a narrow lip rather than painted lines.
	for j in 3:
		var width=.258+.025*j
		var depth=.209+.017*j
		press(40,[.0,.17,.369,.58,.691,.811,.866,.909,.945,.985,1.],["mail","flank","flank","plate","plate","plate","crown","edge","steel","flank","black"],func(u,v):
			var a=TAU*u
			var prow=pow(maxf(cos(a),.0),4.)
			var rise=.202+.119*j-.151*v-(.061+.015*j)*prow
			var w=.014*v+.009*sin(PI*v)-.019*smoothstep(.932,1.,v)
			return Vector3((width+w)*sin(a),rise,(depth+w+.019*prow)*cos(a))
		)
	for s in [-1.,1.]:
		for j in 2:
			var anchor=Vector3(s*(.213+.017*j),.097+.123*j,.152+.016*j)
			pin(anchor,.027,"bronze")
			pin(anchor+Z*.008,.016,"edge")

func shin_fold():
	# A separate, tapered shin guard with a protected ridge over the ankle.
	var sections=[.0,.106,.19,.29,.47,.71,.848,.887,.911,.957,.998]
	var paint=["black","flank","plate","plate","plate","plate","plate","crown","edge","steel","black"]
	press(26,sections,paint,func(u,t):
		var a=lerpf(-1.216,1.216,u)
		var point=pow(maxf(cos(a),.0),4.)
		var h=.138+.385*t+.084*point*t
		var r=.198-.079*t+.007*sin(PI*t)-.017*smoothstep(.927,.998,t)
		var z=r+.006+.024*point
		return Vector3(sin(a)*r*.923,h,z*cos(a))
	)
	for sign_x in [-1.,1.]:
		var a=Vector3(.177*sign_x,.132,.076)
		var b=Vector3(.112*sign_x,.526,.049)
		tube(a,b,.007,.005,"steel",7)
		ball(a,.027*Vector3.ONE,"bronze",Vector3.ZERO,10)
		ball(b,.018*Vector3.ONE,"steel",Vector3.ZERO,10)
	tube(Vector3(.0,.158,.228),Vector3(.0,.585,.151),.007,.002,"edge",7)

func knee_boss():
	# The articulated guard overlaps, but never shares a ring with, the calf.
	var crown=Vector3(.0,-.235,.156)
	var peak=Vector3(.0,-.024,.254)
	var apex=Vector3(.0,.183,.171)
	for side in [-1.,1.]:
		var mid=Vector3(.163*side,.002,.142)
		var bevel=Vector3(.104*side,-.039,.206)
		var hinge=Vector3(.192*side,.018,.067)
		facet(crown,peak,bevel,"crown")
		facet(peak,apex,bevel,"plate")
		facet(crown,bevel,mid,"plate")
		facet(mid,bevel,apex,"flank")
		facet(crown,mid,hinge,"flank")
		facet(mid,apex,hinge,"iron")
		tube(crown,bevel,.007,.006,"edge",7)
		tube(bevel,mid,.006,.004,"steel",7)
		tube(mid,apex,.006,.005,"steel",7)
		ball(hinge,.047*Vector3.ONE,"iron",Vector3.ZERO,10)
		ball(hinge+X*.012*side,.028*Vector3.ONE,"bronze",Vector3.ZERO,10)
	tube(crown,peak,.005,.006,"steel",7)
	tube(peak,apex,.006,.003,"edge",7)

func toe_plates():
	# Convex toe armour over a continuous vamp. A returned edge closes
	# each section without a chain of tiny cylinders on the shoe.
	for j in 3:
		var z=.083+j*.103
		var h=.233-j*.045
		var tint="plate" if j!=1 else "flank"
		press(22,[.0,.078,.229,.418,.687,.874,.926,1.],["flank",tint,tint,tint,tint,"crown","steel","flank"],func(u,v):
			var a=PI*u
			var arch=sin(a)
			var pressed=.006*sin(PI*v)-.011*smoothstep(.889,1.,v)
			var r=.134-.009*j-.016*v+pressed
			var y=.047+(h-.047-.039*v+pressed)*arch
			return Vector3(cos(a)*r,y,z+.13*v+.026*arch)
		)

func face(head):
	start(head,"Sallet")
	lat([[-.304,.114,.113,.0,.014],[-.232,.197,.186,.0,.024],[-.128,.212,.210],[.036,.213,.231],[.144,.191,.214],[.216,.17,.179],[.245,.11,.12],[.267,.066,.059],[.282,.009,.01]],"flank",32)
	lat([[-.253,.151,.164,.0,-.047],[-.176,.238,.197,.0,-.064],[-.073,.204,.204,.0,-.061],[.061,.213,.208,.0,-.045],[.177,.19,.204,.0,-.016],[.236,.155,.154],[.268,.101,.094],[.282,.017,.019]],"plate",32)
	var nose=Vector3(0,-.096,.393)
	var crest_fold=Vector3(0,.303,.141)
	var brow_end=nose.lerp(crest_fold,.84)
	var crown=Vector3(0,.302,.082)
	var jaw=Vector3(0,-.156,.337)
	var chin=Vector3(0,-.325,.229)
	for s in [-1.,1.]:
		var x=X*s
		var brow=x*.143+Vector3(0,-.013,.305)
		var temple=x*.248+Vector3(0,.093,.149)
		var rise=x*.104+Vector3(0,.196,.236)
		var dome=x*.144+Vector3(0,.254,.127)
		var cheek=x*.156+Vector3(0,-.086,.249)
		var bevel=x*.195+Vector3(0,-.189,.147)
		var hinge=x*.243+Vector3(0,-.054,.131)
		var ridge=x*.267+Vector3(0,.141,-.118)
		var rake=x*.257+Vector3(0,.218,-.323)
		var heel=x*.223+Vector3(0,-.118,-.143)
		# Solid face, recessed slit and narrow V-shaped welt.
		# Roll only the folded corner above the brow into the plume seat.
		# The lower visor follows the original stamped surface and side seams.
		var normal=(brow-nose).cross(crest_fold-nose).normalized()
		if normal.z<.0:normal=-normal
		var stamp=func(u,v):
			var t=v*lerpf(.84,1.,u)
			return nose.lerp(brow,u).lerp(crest_fold.lerp(rise,u),t)+normal*.022*sin(u*PI)*sin(t*PI)
		press(7,[.0,.166,.333,.5,.667,.834,1.],"crown",stamp)
		# One uninterrupted steel plate between the eye welt and the comb.
		# Bend the inside of the sheet, with the original four borders fixed.
		var outward=(temple-brow).cross(rise-brow).normalized()
		if outward.z<.0:outward=-outward
		var surface=func(u,t):
			if t<=.68:
				var v=t/.68
				return brow.lerp(temple,u).lerp(rise.lerp(dome,u),v)+outward*.021*sin(PI*u)*sin(PI*v)
			var q=(1.-t)/.32
			var front=stamp.call(q,1.)
			var rear=crown.lerp(dome,q)
			var bend=crest_fold.lerp(rise,q)
			u=lerpf(u,sqrt(u),q*q)
			return front.lerp(bend,u).lerp(bend.lerp(rear,u),u)
		var start_id=vtx.size()
		var rows=[]
		for row in 26:rows.append(row/25.)
		press(22,rows,"plate",func(u,t):
			var span=sin(PI*u)
			var rolling=sin(PI*pow(u,1.44))
			var lo=.68-.214*span
			var hi=.68+.213*span
			if t<=lo or t>=hi or span<.001:return surface.call(u,t)
			var start=surface.call(u,lo)
			var finish=surface.call(u,hi)
			var walk=(start-surface.call(u,lo-.001))*((hi-lo)/.003)
			var back=(finish-surface.call(u,hi+.001))*((hi-lo)/.003)
			var w=(t-lo)/(hi-lo)
			var roll=16.*w*w*(1.-w)*(1.-w)
			return start.bezier_interpolate(start+walk,finish+back,finish,w)+outward*(.0128*rolling*roll)
		)
		# Keep the rolled crown's highlight continuous on both sides of the former fold.
		for j in rows.size():
			var v=rows[j]/.68
			if v<.52:continue
			var q=minf(1.,v)
			var k=smoothstep(.52,.89,v)
			for i in 23:
				var u=i/22.
				var du=(temple-brow).lerp(dome-rise,q)+outward*(.021*PI*cos(u*PI)*sin(q*PI))
				var dv=(rise-brow).lerp(dome-temple,u)+outward*(.021*PI*sin(u*PI)*cos(q*PI))
				var n=du.cross(dv).normalized()
				var roof=Vector3(.24,s*.86,s*.45).normalized()
				n=n.lerp(roof,.54*smoothstep(.77,1.47,v)).normalized()
				var a=start_id+j*23+i
				ns[a]=ns[a].lerp(n,k).normalized()
		# Under the crest, close the break where crest meets the visor.
		press(22,[.0,.045,.11,.22,.4,.56,.73,.88,1.],"plate",func(u,t):
			var seat=Vector3(.0,.294,-.037).lerp(Vector3(.143*s,.232,-.158),u)
			return crown.lerp(dome,u).lerp(seat,t)+Y*.013*sin(PI*u)*sin(PI*t)
		)
		tube(crown,dome,.006,.003,"edge",7)
		embossed(temple,ridge,x*.143+Vector3(0,.232,-.158),dome,"plate",.022)
		panel(jaw,cheek,brow,nose,"mail")
		panel(cheek,hinge,temple,brow,"mail")
		embossed(chin,bevel,cheek,jaw,"plate",.012)
		panel(cheek,hinge,heel,bevel,"flank")
		facet(heel,bevel,chin,"flank")
		facet(heel,hinge,temple,"plate")
		embossed(hinge,temple,ridge,heel,"plate",.012)
		tube(nose,brow,.014,.013,"gold",8)
		tube(brow,temple,.013,.007,"gilt",8)
		tube(cheek,hinge,.009,.004,"bronze",7)
		tube(jaw,cheek,.008,.009,"steel",8)
		tube(bevel,chin,.008,.004,"edge",6)
		# Paired vent stampings set below the visor instead of projecting
		# metal horns or copying the reference helmet.
		for slot in 3:
			var u=.204+.214*slot
			var high=jaw.lerp(cheek,u)
			var low=chin.lerp(bevel,u)
			var lip=(Z+.45*x)*.016
			var a=high.lerp(low,.25)+lip
			var b=high.lerp(low,.72)+lip
			tube(a,b,.008,.006,"mail",7)
			tube(a+x*.008,b+x*.008,.002,.002,"steel",6)
		var slit=nose.lerp(jaw,.447).lerp(brow.lerp(cheek,.416),.236)+Z*.014
		var corner=brow.lerp(cheek,.432)+Z*.013
		var end_eye=temple.lerp(hinge,.389)+Z*.006
		facet(slit,corner-Y*.012,corner+Y*.012,"eye")
		facet(end_eye,corner-Y*.012,corner+Y*.012,"ember")
		# Layered guards sweep towards the nape, below the dome.
		var plate=x*.285+Vector3(0,.011,-.029)
		pin(plate+x*.007,.038,"bronze")
		pin(plate+x*.019,.022,"iron")
		var ear=x*.245+Vector3(0,-.063,.112)
		var fold=x*.248+Vector3(0,-.086,-.204)
		embossed(ear,temple,ridge,plate,"crown",.013)
		facet(plate,ridge,rake,"plate")
		panel(ear,plate,fold,heel,"flank")
		facet(plate,rake,fold,"plate")
		facet(rake,ridge,Vector3(.122*s,.181,-.213),"flank")
		facet(rake,Vector3(.122*s,.181,-.213),fold,"flank")
		tube(temple,ridge,.011,.009,"gilt",8)
		tube(ridge,rake,.009,.001,"gold",8)
		tube(plate,rake,.009,.001,"steel",8)
		tube(plate,ear,.009,.004,"steel",7)
		tube(ear,rake,.016,.001,"gilt",7)
		tube(cheek,bevel,.006,.008,"crown",6)
		tube(temple,dome,.007,.004,"steel",7)
		var rear=Vector3(.079*s,.121,-.239)
		facet(rear,heel,rake,"flank")
		tube(fold,rake,.006,.003,"steel",6)
	lock([nose,Vector3(.0,.079,.268),Vector3(.0,.193,.203),brow_end,Vector3(.0,.274,.153),Vector3(.0,.295,.12),crown,Vector3(.0,.297,.019)],[.008,.012,.01,.008,.007,.006,.005,.004],"steel",.717,9,4,X)
	tube(jaw,chin,.009,.005,"steel",7)
	lat([[.259,.083,.09],[.294,.08,.085],[.32,.071,.071]],"bronze",16,0,.0,-Z*.034)
	end()
	var plume=start(head,"Plume")
	plume.position=Vector3(.0,.277,-.044)
	var path=[Vector3.ZERO,Vector3(0,.158,-.006),Vector3(0,.299,-.119),Vector3(0,.358,-.289),Vector3(.006,.334,-.431),Vector3(.024,.264,-.565),Vector3(.028,.166,-.682),Vector3(.016,.109,-.772)]
	vane(path,[.062,.098,.121,.133,.141,.097,.066,.002],[.066,.112,.121,.116,.109,.092,.044,.002],"wine",X,.01,22,6)
	for i in 8:
		var a=TAU*(i+.133)/8.
		var tuft=[]
		for j in path.size():
			var taper=sin(PI*float(j)/7.)
			var p=path[j]
			var f=(path[mini(j+1,7)]-path[maxi(j-1,0)]).normalized()
			p+=(X*cos(a)+f.cross(X)*sin(a))*(.027+.083*taper)
			p.y+=.055*cos(a)*pow(j/7.,3.)
			p.z+=.152*sin(a*1.813)*pow(j/7.,3.)
			tuft.append(p)
		vane(tuft,[.016,.031,.036,.046,.043,.038,.017,.001],[.01,.025,.033,.042,.035,.031,.013,.001],"wine" if i%3 else "silk",X,.037,12,5)
	end()

func costume(pelvis,chest):
	start(chest,"Cuirass")
	lat([[-.159,.268,.226],[.114,.24,.205],[.34,.274,.204],[.64,.36,.246],[.822,.352,.235],[.965,.161,.184],[1.243,.139,.151]],"mail",28)
	# A narrow articulated waist, a single breastplate tapering to a point.
	breast_lames()
	lat([[.243,.266,.204],[.356,.31,.245],[.523,.387,.302],[.669,.423,.304],[.803,.41,.267],[.887,.318,.219],[.954,.219,.183]],"plate",32)
	lat([[.841,.292,.275],[.898,.284,.269],[.928,.262,.256],[.943,.248,.244],[.93,.175,.156]],"flank",28,0,.0,Vector3(.0,.0,-.069),Vector3(.286,.0,.0))
	lat([[.861,.232,.198],[.947,.217,.192],[1.023,.197,.172],[1.097,.177,.155],[1.23,.149,.148]],"black",32)
	# Fold the lining back into the neck instead of crossing two sleeves
	# of nearly equal radius. The front stays down below the chin.
	press(40,[.0,.21,.43,.62,.72,.80,.89,1.],"wine",func(u,v):
		var a=u*TAU
		var rim=.231+.007*sin(v*PI)-.066*smoothstep(.67,1.,v)
		var hem=.994-.029*cos(a)+.009*sin(a*3.+2.79)
		var y=lerpf(.866,hem,smoothstep(.0,.79,v))-.026*smoothstep(.84,1.,v)
		return Vector3(sin(a)*rim,y,cos(a)*rim*.839)
	)
	# A dark padded gorget, pinched at the front to give the helmet
	# room. The narrow wine lining reads as cloth between metal shells.
	press(40,[.0,.13,.335,.481,.623,.811,.912,.986,1.],"hide",func(u,v):
		var a=u*TAU
		var neck=.246+.091*(1.-v)+.027*sin(v*PI)
		var fold=.031*sin(a*3.+v*2.79)
		return Vector3(sin(a)*neck,.864+.16*v+fold-.051*cos(a),cos(a)*neck*.818)
	)
	for s in [-1.,1.]:
		var a=Vector3(0,.241,.216)
		var b=Vector3(0,.569,.344)
		var c=Vector3(0,.824,.273)
		var d=Vector3(.146*s,.403,.248)
		var arm=Vector3(.371*s,.558,.165)
		var crest=Vector3(.289*s,.829,.192)
		var middle=Vector3(.206*s,.665,.272)
		facet(a,b,d,"plate")
		embossed(d,b,middle,arm,"plate",.019)
		embossed(b,c,crest,middle,"crown",.026)
		tube(a,d,.006,.008,"steel",6)
		tube(d,arm,.008,.005,"steel",6)
		# Twin recessed borders catch a narrow rim. The small V in the
		# centre is the only warm accent on the cuirass.
		var bottom=Vector3(0,.523,.355)
		var point=Vector3(.318*s,.909,.207)
		var sweep=Vector3(.16*s,.691,.312)
		lock([bottom,sweep,point,Vector3(.327*s,.916,-.03)],[.021,.031,.021,.01],"flank",.63,8,4,Z)
		lock([bottom+Z*.007,sweep+Z*.02,point+Z*.009],[.009,.011,.007],"steel",.78,6,4,Z)
		var ruby=Vector3(0,.702,.346)
		facet(bottom,ruby,Vector3(.106*s,.69,.326),"steel")
		facet(bottom,ruby,Vector3(.043*s,.665,.351),"bronze")
		facet(bottom+Z*.007,Vector3(.012*s,.655,.358),Vector3(.083*s,.701,.343),"iron")
		lock([Vector3(0,.809,.268),Vector3(.141*s,.882,.226),Vector3(.254*s,.93,.019),Vector3(.183*s,.912,-.201)],[.056,.049,.073,.064],"dye",.58,10,5,Y)
	lozenge(Vector3(0,.621,.351),.029,.055,.018,"core")
	# The fastener is rigidly seated on the backplate. Both returns
	# turn inward under the shoulders, never up into the silhouette.
	var hub=Vector3(0,.81,-.342)
	for sign_x in [-1.,1.]:
		var curve=[hub,Vector3(.079*sign_x,.828,-.331),Vector3(.162*sign_x,.848,-.288),Vector3(.218*sign_x,.854,-.223),Vector3(.257*sign_x,.848,-.142)]
		lock(curve,[.021,.019,.017,.014,.008],"bronze",.71,9,4,Y)
	lozenge(hub+Z*.011,.074,.067,-.034,"gilt")
	lozenge(hub-Z*.018,.038,.041,-.018,"gold")
	end()
	start(pelvis,"Fauld")
	lat([[-.186,.31,.222],[-.047,.326,.247],[.076,.26,.229],[.108,.268,.223]],"black")
	lat([[-.043,.311,.251],[.024,.305,.243],[.088,.275,.234]],"hide",24)
	for s in [-1.,1.]:
		var inner=Vector3(0,-.081,.293)
		var hook=Vector3(.186*s,.081,.215)
		var crest=Vector3(.089*s,.051,.288)
		# The double belt, offset from the blue-black waist, is stitched
		# to the rolled hip plates instead of a single yellow triangle.
		var inside=Vector3(.034*s,-.025,.288)
		var top=Vector3(.026*s,.057,.284)
		panel(inside,top,Vector3(.284*s,.066,.166),Vector3(.276*s,-.016,.182),"hide")
		tube(top,Vector3(.284*s,.066,.166),.006,.006,"bronze",7)
		tube(inside,Vector3(.276*s,-.016,.182),.005,.006,"iron",7)
		for j in 2:
			pin(Vector3((.143+j*.062)*s,.014,.253-j*.024),.019,"bronze")
		facet(inner,crest,hook,"iron")
		facet(crest,hook,Vector3(.13*s,.109,.25),"flank")
		tube(hook,inner,.009,.006,"bronze")
		lock([hook,Vector3(.26*s,.074,.126),Vector3(.289*s,.074,-.024),Vector3(.168*s,.077,-.195)],[.014,.015,.014,.014],"bronze")
	lozenge(Vector3(0,.009,.276),.075,.104,.051,"bronze")
	lozenge(Vector3(0,.011,.302),.046,.083,.043,"iron")
	# Folded sash trapped between belt and overlapping faulds. No loose
	# forward ends to clip through a raised knee or obscure the rear leg.
	for s in [-1.,1.]:
		var apex=Vector3(0,-.137,.305)
		var over=Vector3(0,-.063,.297)
		var edge=Vector3(.241*s,.011,.173)
		var side=Vector3(.252*s,-.061,.188)
		var fold=Vector3(.146*s,-.092,.261)
		var lip=Vector3(.135*s,-.015,.259)
		panel(over,lip,fold,apex,"wine")
		panel(lip,edge,side,fold,"dye")
		tube(fold,apex,.008,.008,"red",6)
		var t=Vector3(0,-.218,.313)
		var f=Vector3(.16*s,-.137,.263)
		var tip=Vector3(.255*s,-.103,.193)
		panel(apex,fold,f,t,"plate")
		panel(fold,side,tip,f,"flank")
		tube(t,f,.008,.007,"steel",5)
		tube(f,tip,.007,.006,"steel",5)
	end()
	cloth(chest.get_parent())

func mantle_vertex(u,t):
	var v=2.*u-1.
	var hem=.116*(1.-absf(v))+.343*exp(-pow((absf(v)-.453)*5.7,2.))+.025*sin(v*9.33)
	var side=.303+.373*t+.319*t*t+.059*sin(t*6.37+1.8*v)*t
	var roll=.084*sin(12.9*u+1.83*t)+.036*cos(20.8*u-1.662*t)
	var wave=.192*t*sin(t*6.47-.42+v*1.572)
	return Vector3(v*side-.106*t*t,-2.457*t+1.18*hem*pow(t,5.)+.077*v*v,-.211-.37*t+v*v*.184+roll*(.253+.747*t)+wave)
func cloth(base):
	start(base,"Cloak")
	const WIDTH=68
	const LEN=55
	for row in LEN+1:
		for column in WIDTH+1:
			var u=float(column)/WIDTH
			var t=float(row)/LEN
			var p=mantle_vertex(u,t)
			var dx=mantle_vertex(u+.001,t)-mantle_vertex(u-.001,t)
			var dy=mantle_vertex(u,t+.001)-mantle_vertex(u,t-.001)
			var q=vtx.size()
			vtx.append(p)
			ns.append(dx.cross(dy).normalized())
			uv.append(Vector2(u,t))
			cols.append(materials["red"])
			if row>0 and column>0:
				var k=q-WIDTH-1
				indices.append_array(PackedInt32Array([k-1,k,q,q,q-1,k-1]))
	end()

# Y goes from the joint to its child. The shoulder cap is round even
# when the upper arm reaches behind the breastplate.
# The front crest tapers into two rolled wings. Both returns are solid
# and overlap the shin and thigh so light cannot leak through the hinge.
func knee_shell(a,h):
	var crest=pow(maxf(.0,cos(a*.986)),2.71)
	var front=maxf(.0,1.-absf(a)*.923)
	var y=lerpf(-.112-.106*crest,.093+.071*crest,h)
	var dome=sin(h*PI)
	var x=sin(a)*(.154+.029*dome+.004*h)
	var z=cos(a)*(.158+.045*dome+.006*h)+front*(.009+.014*dome)
	return Vector3(x,y,z)

func poleyn():
	lat([[-.179,.137,.142],[-.099,.158,.168],[.0,.171,.179],[.13,.171,.174],[.17,.157,.154]],"flank",32)
	var first=vtx.size()
	const STEPS=36
	const BANDS=13
	for j in BANDS+1:
		var h=j/float(BANDS)
		for k in STEPS+1:
			var a=(2.*k/float(STEPS)-1.)*2.046
			var p=knee_shell(a,h)
			var tangent=knee_shell(a+.008,h)-knee_shell(a-.008,h)
			var fall=knee_shell(a,h+.008)-knee_shell(a,h-.008)
			vtx.append(p)
			ns.append(tangent.cross(fall).normalized())
			uv.append(Vector2(a,h))
			cols.append(materials["plate"].lerp(materials["flank"],smoothstep(.457,1.,h)*.781))
			if k==0 or j==0:continue
			var d=first+j*(STEPS+1)+k
			var c=d-1
			var b=d-STEPS-1
			indices.append_array(PackedInt32Array([b-1,c,b,b,c,d]))
	for k in STEPS:
		var a=(2.*k/float(STEPS)-1.)*2.046
		var b=a+4.092/float(STEPS)
		for h in [.0,1.]:
			var p=knee_shell(a,h)
			var q=knee_shell(b,h)
			var y=.032 if h==.0 else -.029
			panel(p,q,q*.821+Y*y,p*.821+Y*y,"flank")
			tube(p,q,.006,.006,"steel" if h==.0 else "flank",6)
	for s in [-1.,1.]:
		var hinge=knee_shell(s*1.47,.446)
		pin(hinge,.038,"bronze")
		pin(hinge+X*.011*s,.027,"gilt")
	for j in BANDS:
		var f=j/float(BANDS)
		tube(knee_shell(.0,f),knee_shell(.0,(j+1)/float(BANDS)),.005,.005,"steel" if j<=3 else "plate",6)

func limbs(base,i):
	var id=str(i)
	var side=i*2.-1.
	start(base,"Arm"+id)
	lat([[-.083,.16,.161],[.202,.197,.197],[.32,.144,.151],[.553,.131,.129]],"mail",22)
	ball(Vector3(.0,-.033,.0),Vector3(.465,.391,.435),"flank")
	arm_lames()
	ball(Vector3(.0,.51,.0),Vector3(.286,.293,.293),"black")
	end()
	start(base,"Shoulder"+id)
	pauldron()
	end()
	start(base,"Vambrace"+id)
	ball(Vector3(.0,.006,.0),Vector3(.322,.326,.336),"black")
	loft([[-.063,.0,.193,.191],[.033,.0,.189,.184],[.124,.0,.173,.177],[.25,.006,.135,.142],[.353,.005,.111,.126],[.41,.0,.117,.125],[.474,.0,.093,.098]],"plate",Vector3.ZERO,Basis(X,-PI*.5),40,4,.886)
	for a in [-.067,.382]:
		var r=.196 if a<0. else .118
		lat([[a,r,r],[a+.011,r+.014,r+.013],[a+.034,r+.013,r+.012],[a+.047,r,r]],"gilt" if a<0 else "steel",20)
		arc(Y*(a+.014),r+.011,.008,"gold" if a<0 else "plate")
	for s in [-1.,1.]:
		var crest=Vector3(0,-.073,.205)*Vector3(1,1,s)
		embossed(crest,Z*.201*s+X*.082,Z*.14*s+Y*.317+X*.019,Z*.139*s+Y*.354,"crown",.006)
		embossed(crest,Z*.201*s-X*.082,Z*.14*s+Y*.317-X*.019,Z*.139*s+Y*.354,"plate",.006)
		tube(crest,Z*.131*s+Y*.346,.008,.001,"steel",6)
	end()
	start(base,"Grip"+id)
	ball(Vector3(.0,.0,-.024),Vector3(.217,.294,.239),"mail")
	for k in 4:
		var center=Vector3(.034*side,(k-1.5)*.058,.068)
		ball(center,Vector3(.178-.01*k,.058,.137),"flank" if k>0 else "plate",Vector3(0,.173*side,.0),12)
		ball(center+X*.038*side,Vector3(.082,.06,.149),"plate",Vector3(0,.182*side,.0),10)
	for j in 3:
		var h=-.092+.081*j
		var mid=Vector3(.017*side,h,-.109)
		ball(mid,Vector3(.19,.103,.098),"flank",Vector3(.18,.0,.08),12)
		tube(mid-X*.063-Y*.017-Z*.045,mid+X*.063-Y*.017-Z*.045,.006,.006,"steel",7)
	ball(Vector3(-.052*side,.044,.039),Vector3(.126,.176,.175),"plate",Vector3(.19,.08,side*.713))
	end()
	# The acoladed waist plates overlap a continuous dark arming layer down to
	# the boot. Each moving plate is recessed into the adjacent one.
	start(base,"Thigh"+id)
	tassets(side)
	ball(Vector3(.0,.071,.0),Vector3(.409,.483,.42),"mail")
	lat([[-.06,.174,.178],[.089,.193,.196],[.271,.184,.196],[.448,.174,.181],[.601,.148,.152],[.738,.127,.138],[.822,.116,.129]],"black",28)
	loft([[.118,.0,.178,.191],[.176,.0,.19,.196],[.236,.0,.197,.201],[.385,.0,.181,.193],[.505,-.006,.165,.18],[.599,-.008,.158,.167],[.642,-.004,.163,.171],[.669,.0,.153,.162]],"flank",Vector3.ZERO,Basis(X,-PI*.5),32,3,.935)
	# Leather retaining strap and a forged upper shell under the tassets.
	press(32,[.0,.183,.316,.671,.782,.865,.9,.936,1.],["flank","plate","plate","plate","plate","crown","edge","steel","mail"],func(u,v):
		var a=TAU*u
		var line=pow(absf(sin(a)),3.)
		var h=.127+.289*v+.066*v*line
		var w=.21-.024*v-.013*smoothstep(.91,1.,v)
		return Vector3(sin(a)*w,h,cos(a)*(w+.006))
	)
	lat([[.476,.168,.181],[.484,.18,.193],[.524,.177,.19],[.529,.172,.182]],"hide",32)
	lat([[.479,.176,.188],[.486,.182,.194]],"bronze",28)
	var loop=Vector3(side*.142,.506,-.115)
	ball(loop,.051*Vector3(1.14,1.,.71),"iron",Vector3.ZERO,10)
	ball(loop+Vector3(.006*side,.0,-.009),.028*Vector3.ONE,"bronze",Vector3.ZERO,10)
	lat([[.59,.16,.166],[.601,.161,.169],[.61,.155,.159]],"iron",28)
	lat([[.593,.14,.154],[.642,.152,.164],[.69,.154,.164],[.72,.15,.151],[.805,.142,.137]],"flank",32)
	end()
	start(base,"Greave"+id)
	# Continuous articulated liner, covered even in deep flexion.
	lat([[-.076,.117,.121],[.096,.139,.144],[.29,.143,.164],[.496,.109,.111],[.688,.098,.104],[.748,.091,.097]],"mail")
	ball(Vector3(.0,.009,-.006),Vector3(.324,.364,.341),"mail",Vector3.ZERO,28)
	lat([[-.078,.152,.163],[.004,.165,.175],[.081,.172,.185],[.167,.173,.18]],"flank",30)
	lat([[.058,.128,.144],[.105,.161,.171],[.159,.177,.188,.0,-.006],[.247,.172,.186,.0,-.014],[.313,.158,.173,.0,-.016],[.425,.131,.148,.0,-.01],[.531,.113,.121,.0,.003],[.604,.111,.114],[.658,.127,.13],[.678,.122,.129]],"plate",32)
	lat([[.074,.169,.188,.0,-.003],[.097,.178,.195,.0,-.004],[.141,.181,.192,.0,-.009],[.153,.182,.193,.0,-.009],[.163,.178,.19,.0,-.008]],"plate",32)
	shin_fold()
	lat([[.591,.112,.116],[.616,.122,.124],[.656,.134,.141],[.667,.126,.132],[.673,.111,.123]],"flank",30)
	lat([[.599,.118,.122],[.613,.123,.125],[.622,.124,.129]],"gilt",30)
	lat([[.619,.123,.129],[.624,.125,.129]],"bronze",30)
	end()
	# A separate poleyn on the angle bisector, with rolled cheeks that cap
	# both the upper and the lower leg. The diamond follows the complete knee.
	start(base,"Poleyn"+id)
	poleyn()
	knee_boss()
	end()
	start(base,"Sabatons"+id)
	# Heel cup and the greave share a recessed ankle pivot.
	ball(Y*.189,Vector3(.225,.248,.232),"black",Vector3.ZERO,22)
	lat([[.004,.006,.009,.0,.141],[.006,.111,.258,.0,.141],[.021,.125,.276,.0,.148],[.059,.129,.275,.0,.147],[.073,.12,.258,.0,.14]],"mail",32)
	lat([[.047,.127,.274,.0,.145],[.081,.131,.268,.0,.142],[.136,.131,.218,.0,.087],[.193,.119,.164,.0,.044],[.232,.113,.126,.0,.009],[.277,.091,.092]],"flank",28)
	toe_plates()
	end()

func greatsword(base):
	start(base,"Eidolon")
	lat([[-.446,.06,.061],[-.417,.051,.053],[.497,.052,.051],[.563,.112,.11]],"hide",16)
	for i in 12:
		var y=-.412+i*.073
		lat([[y,.055,.056],[y+.017,.055,.056]],"buckle",14,0,.0,Vector3.ZERO,Vector3(.156,0,.0))
	for h in [-.427,-.38,.426,.496]:
		lat([[h,.065,.069],[h+.023,.069,.072]],"gilt",16)
	lat([[-.554,.027,.026],[-.49,.087,.089],[-.435,.08,.08],[-.415,.056,.06]],"bronze",8)
	arc(-Y*.475,.085,.012,"gold")
	# Wide blackened fuller, two silver bevels, shoulders swept back into
	# the guard. True point position remains at 3.29, including the thrust.
	var rows=[[.514,.101,.073],[.649,.195,.102],[.747,.319,.109],[.807,.254,.106],[1.041,.209,.094],[2.296,.191,.081],[2.919,.174,.074],[3.29,.0,.0]]
	for s in [-1.,1.]:
		var side=X*s
		# The crossguard has mass behind it even in profile.
		var cross=[Y*.582,side*.116+Y*.581,side*.306+Y*.607,side*.464+Y*.617,side*.49+Y*.619]
		lock(cross,[.139,.104,.062,.087,.078],"iron",.97,12,4,Z)
		lock([Y*.493,Y*.503+side*.106,Y*.556+side*.297,Y*.545+side*.462],[.015,.023,.015,.012],"gilt",1.,8,3,Z)
		var endcap=Y*.617+side*.47
		tube(endcap-side*.038,endcap+side*.029,.098,.11,"gilt",10)
		tube(endcap+side*.029,endcap+side*.077,.11,.061,"gold",10)
		for face_side in [-1.,1.]:
			var normal=Z*face_side
			for i in rows.size()-1:
				var a=rows[i]
				var b=rows[i+1]
				var mid=Y*a[0]+normal*a[2]
				var top=Y*b[0]+normal*b[2]
				var out0=Y*a[0]+side*a[1]
				var out1=Y*b[0]+side*b[1]
				var l=mid.lerp(out0,.614)
				var r=top.lerp(out1,.614)
				var seat=mid.lerp(out0,.21)
				var heel=top.lerp(out1,.21)
				panel(mid,top,heel,seat,"fuller")
				panel(seat,heel,r,l,"blade")
				panel(l,r,out1,out0,"silver" if s==face_side else "steel")
				tube(out0,out1,.008,.003,"nick",6)
				var vein=[.0,.014,.022,.018,.011,.008,.013,.0]
				panel(mid+normal*.003,top+normal*.003,top+side*vein[i+1]+normal*.003,mid+side*vein[i]+normal*.003,"bright")
			var seed=Y*1.189+normal*.103
			var root=Y*.713+side*.183+normal*.101
			var bend=Y*.813+side*.051+normal*.113
			facet(seed,bend,root,"venom")
			facet(seed,bend,Y*.773+normal*.115,"bright")
			lock([Y*.64+normal*.109,Y*.726+side*.179+normal*.112,Y*.767+side*.308+normal*.041],[.026,.021,.004],"iron",.831)
	for f in [-1.,1.]:
		lozenge(Vector3(0,.574,.095*f),.121,.134,.068*f,"bronze")
		lozenge(Vector3(0,.574,.132*f),.079,.094,.062*f,"gold")
		lozenge(Vector3(0,.574,.153*f),.053,.081,.061*f,"iron")
	end()

func dress(base,pelvis,chest,head):
	face(head)
	costume(pelvis,chest)
	for i in 2:limbs(base,i)
	greatsword(base)
	return joints
