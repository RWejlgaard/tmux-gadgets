# Where the sun and satellites are, seen from a place on earth. For awk programs that are
# put after this file. Times are in seconds since 1970, and angles in degrees.

function rad(d) { return d * 0.017453292519943295 }
function deg(r) { return r * 57.29577951308232 }
function asin(x) { return atan2(x, sqrt(1 - x * x)) }
function mod(x, n) { x -= int(x / n) * n; return x < 0 ? x + n : x }

# How far the earth has turned
function sidereal(t) { return mod(280.46061837 + 360.98564736629 * (t / 86400 - 10957.5), 360) }

# Height of the sun above the horizon
function sun_height(t, lat, lon,    d, g, l, e, ra, dec, h) {
    d = t / 86400 - 10957.5
    g = rad(357.529 + 0.98560028 * d)
    l = rad(280.459 + 0.98564736 * d + 1.915 * sin(g) + 0.020 * sin(2 * g))
    e = rad(23.439 - 0.00000036 * d)
    ra = atan2(cos(e) * sin(l), cos(l)); dec = asin(sin(e) * sin(l))
    h = rad(sidereal(t) + lon) - ra
    return deg(asin(sin(rad(lat)) * sin(dec) + cos(rad(lat)) * cos(dec) * cos(h)))
}

# read_orbit <first line> <second line>: the two lines that describe an orbit
function read_orbit(one, two,    year, n) {
    year = 2000 + substr(one, 19, 2)
    epoch = ((year - 1970) * 365 + int((year - 1969) / 4) + substr(one, 21, 12) - 1) * 86400
    drag = substr(one, 34, 10) + 0
    incl = rad(substr(two, 9, 8)); node = substr(two, 18, 8) + 0
    ecc = ("0." substr(two, 27, 7)) + 0; perigee = substr(two, 35, 8) + 0
    anomaly = substr(two, 44, 8) + 0; turns = substr(two, 53, 11) + 0
    n = turns * 6.283185307179586 / 86400
    axis = exp(log(398600.4418 / (n * n)) / 3)
    # The earth isn't round, which slowly turns the orbit. In degrees a day.
    n = 1.5 * 0.00108262668 * (6378.137 / (axis * (1 - ecc * ecc))) ^ 2 * turns * 360
    node_rate = -n * cos(incl); perigee_rate = n * (2 - 2.5 * sin(incl) ^ 2)
}

# Sets sat_height and sat_azimuth as seen from a place, and sat_lat and sat_lon for the
# place it's above. Good for a few days after the lines were made.
function satellite(t, lat, lon,    d, m, e, i, v, r, u, o, x, y, z, s, px, py, pz, la, lo, east, north, up, dist) {
    d = (t - epoch) / 86400
    m = rad(mod(anomaly + 360 * (turns * d + drag * d * d), 360))
    e = m
    for (i = 0; i < 6; i++) e = m + ecc * sin(e)
    v = atan2(sqrt(1 - ecc * ecc) * sin(e), cos(e) - ecc)
    r = axis * (1 - ecc * cos(e))
    u = v + rad(perigee + perigee_rate * d)
    o = rad(mod(node + node_rate * d - sidereal(t), 360))
    x = r * (cos(o) * cos(u) - sin(o) * sin(u) * cos(incl))
    y = r * (sin(o) * cos(u) + cos(o) * sin(u) * cos(incl))
    z = r * sin(u) * sin(incl)
    sat_lat = deg(asin(z / r)); sat_lon = deg(atan2(y, x))
    # From the place to the satellite, on an earth that is a bit flat
    la = rad(lat); lo = rad(lon)
    s = 6378.137 / sqrt(1 - 0.00669438 * sin(la) ^ 2)
    px = x - s * cos(la) * cos(lo); py = y - s * cos(la) * sin(lo); pz = z - s * 0.99330562 * sin(la)
    east = -sin(lo) * px + cos(lo) * py
    north = -sin(la) * cos(lo) * px - sin(la) * sin(lo) * py + cos(la) * pz
    up = cos(la) * cos(lo) * px + cos(la) * sin(lo) * py + sin(la) * pz
    dist = sqrt(east * east + north * north + up * up)
    sat_height = deg(asin(up / dist)); sat_azimuth = mod(deg(atan2(east, north)), 360)
}
