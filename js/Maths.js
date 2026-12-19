.pragma library

class Point2D {
    constructor(x = 0, y = 0) {
        this.x = x
        this.y = y
    }
}

class Vec2D {
    constructor(a, b) {
        this.x = b.x - a.x
        this.y = b.y - a.y
    }

    cross(v) {
        return this.x * v.y - this.y * v.x
    }
}

function pointIsInTriangle(a, b, c, p) {
    let ab = new Vec2D(a, b)
    let bc = new Vec2D(b, c)
    let ca = new Vec2D(c, a)

    let ap = new Vec2D(a, p)
    let bp = new Vec2D(b, p)
    let cp = new Vec2D(c, p)

    let c1 = ab.cross(ap)
    let c2 = bc.cross(bp)
    let c3 = ca.cross(cp)

    if((c1 >= 0 && c2 >= 0 && c3 >= 0) || (c1 <= 0 && c2 <= 0 && c3 <= 0)) {
        return true
    }
    return false
}
