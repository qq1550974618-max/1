extends RefCounted
# One surface per moving shell. Curves are sampled in three dimensions.
var v=PackedVector3Array()
var n=PackedVector3Array()
var uv=PackedVector2Array()
var roles=PackedVector2Array()
var ix=PackedInt32Array()
func point(a,b,c):return Vector3(a,b,c)
func pt(x,y,z):return Vector3(x,y,z)
func vert(p,norm,u,w,m,k=.0):
	v.append(p);n.append(norm.normalized())
	uv.append(Vector2(u,w));roles.append(Vector2(m,k))
func quad(a,b,c,d):
	ix.append(a);ix.append(c);ix.append(b)
	ix.append(a);ix.append(d);ix.append(c)
func mesh():
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=v;a[Mesh.ARRAY_NORMAL]=n
	a[Mesh.ARRAY_TEX_UV]=uv;a[Mesh.ARRAY_TEX_UV2]=roles
	a[Mesh.ARRAY_INDEX]=ix
	var q=ArrayMesh.new()
	q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	return q
func gem(p,r,m,k=.0,s=10,t=6,frame=Basis.IDENTITY):
	var off=v.size()
	for j in t+1:
		var w=float(j)/t
		var lat=(w-.5)*PI
		for i in s+1:
			var u=float(i)/s
			var a=u*TAU
			var dir=pt(sin(a)*cos(lat),sin(lat),cos(a)*cos(lat))
			vert(p+frame*(dir*r),frame*(dir/r),u,w,m,k)
			if i<s and j<t:
				var start=off+(s+1)*j+i
				quad(start,start+1,start+s+2,start+s+1)
func vessel(rows,m,lobes=0,flute=.0,s=28,k=.0):
	var off=v.size()
	for j in rows.size():
		var a=rows[j]
		var b=rows[maxi(0,j-1)]
		var c=rows[mini(rows.size()-1,j+1)]
		var slope=(c[1]-b[1])/maxf(.001,c[0]-b[0])
		var mid=pt(a[3],a[0],a[4])
		for i in s+1:
			var u=float(i)/s
			var x=TAU*u
			var fac=1.+flute*sin(lobes*x)
			var dir=pt(sin(x),0,cos(x))
			var norm=pt(sin(x),-slope,cos(x)*a[1]/maxf(a[2],.004))
			norm+=pt(cos(x),0.,-sin(x))*(-.76*lobes*flute*cos(lobes*x))
			vert(mid+dir*pt(a[1],0,a[2])*fac,norm,u,float(j)/(rows.size()-1),m,k)
			if j<rows.size()-1 and i<s:
				var st=off+(s+1)*j+i
				quad(st,st+1,st+s+2,st+s+1)
func tube(nodes,rr,m,s=7,k=.0):
	var off=v.size()
	var a=Vector3.BACK
	var size=nodes.size()
	for j in size:
		var tang=(nodes[mini(size-1,j+1)]-nodes[maxi(0,j-1)]).normalized()
		var b=tang.cross(a)
		if b.length_squared()<.0001:b=tang.cross(Vector3.UP)
		b=b.normalized()
		a=b.cross(tang).normalized()
		var rad=rr[j] if rr is Array or rr is PackedFloat32Array else rr
		for i in s+1:
			var u=float(i)/s
			var dir=a*cos(TAU*u)+b*sin(TAU*u)
			vert(nodes[j]+dir*maxf(.00027,rad),dir,u,float(j)/(size-1),m,k)
			if j<size-1 and i<s:
				var st=off+j*(s+1)+i
				quad(st,st+1,st+s+2,st+s+1)
func curl(nodes,w0,w1,m,segments=10,bump=.0,k=.0):
	var pts=[]
	var rr=[]
	for i in segments+1:
		var t=float(i)/segments
		pts.append(nodes[0].bezier_interpolate(nodes[1],nodes[2],nodes[3],t))
		rr.append(lerpf(w0,w1,t)+sin(t*PI)*bump)
	tube(pts,rr,m,6,k)
func tor(p,rad,a,b,thick,m,steps=35,s=6,squash=1.):
	var pts=[]
	for i in steps+1:
		var t=lerpf(a,b,i/float(steps))
		pts.append(p+pt(cos(t)*rad,sin(t)*rad*squash,0.))
	tube(pts,thick,m,s)
func petal(ctrl,wid,m,k=.0,side=1.,bend=.0,steps=13):
	var off=v.size()
	for i in steps+1:
		var t=float(i)/steps
		var center=ctrl[0].bezier_interpolate(ctrl[1],ctrl[2],ctrl[3],t)
		var along=ctrl[0].bezier_derivative(ctrl[1],ctrl[2],ctrl[3],t).normalized()
		var across=pt(-along.y,along.x,.0).normalized()
		var w=wid*pow(maxf(.0001,sin(t*PI)),.67)*(1.37-.76*t)
		for j in 7:
			var f=(j-3.)/3.
			var d=f*(1.-side*.23*f)
			var q=center+across*d*w+Vector3.BACK*(w*(.43-.404*absf(f))+bend*d*t*(1.-smoothstep(.782,1.,t)))
			var norm=Vector3.BACK+across*f*.69-along*.111
			vert(q,norm,t,(f+1.)*.5,m,k)
			if i<steps and j<6:
				var st=off+i*7+j
				quad(st,st+7,st+8,st+1)
func glass_wing(sign1,profile,m,sub=6):
	var off=v.size()
	var nsteps=(profile.size()-1)*sub
	for j in nsteps+1:
		var r=j/float(sub)
		var i=mini(floori(r),profile.size()-2)
		var s=r-i
		var row=[]
		for d in 4:
			var t=profile[maxi(i-1,0)][d]
			var a=profile[i][d]
			var b=profile[i+1][d]
			var c=profile[mini(i+2,profile.size()-1)][d]
			row.append(a+.5*s*((b-t)+s*((2.*t-5.*a+4.*b-c)+s*(-t+3.*a-3.*b+c))))
		var u=j/float(nsteps)
		for k in 21:
			var f=k/20.
			var fold=sin(PI*u)*sin(PI*f)
			var camber=fold*(.106+.027*cos(PI*f)+.015*sin(TAU*u))
			var local=pt(row[0]*sign1,lerpf(row[1],row[2],f),row[3]+camber)
			vert(local,Vector3.BACK,u,f,m,sign1)
			if j<nsteps and k<20:
				var st=off+j*21+k
				quad(st,st+21,st+22,st+1)
	# Smooth the curved foil across sections without changing wing markings.
	# At the curled tips the tangent can fold back, so keep a common front.
	for j in nsteps+1:
		for k in 21:
			var idx=off+j*21+k
			var along=v[off+mini(nsteps,j+1)*21+k]-v[off+maxi(0,j-1)*21+k]
			var across=v[off+j*21+mini(20,k+1)]-v[off+j*21+maxi(0,k-1)]
			var surface=across.cross(along)*sign1
			if surface.length_squared()>1.e-12:
				surface=surface.normalized()
				surface.z=absf(surface.z)
				n[idx]=surface.lerp(Vector3.BACK,.29).normalized()
func jewel(p,rx,ry,depth,m,k=.0):
	var pts=[p+Vector3.LEFT*rx,p+Vector3.UP*ry,p+Vector3.RIGHT*rx,p+Vector3.DOWN*ry]
	var q=p+Vector3.BACK*depth
	for i in 4:
		var a=pts[i]
		var b=pts[(i+1)%4]
		var no=(b-q).cross(a-q)
		var start=v.size()
		vert(q,no,.5,.5,m,k);vert(a,no,0.,1.,m,k);vert(b,no,1.,1.,m,k)
		ix.append(start);ix.append(start+1);ix.append(start+2)
