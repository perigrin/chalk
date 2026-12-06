sub gcd { my ($a, $b) = @_; ($a, $b) = ($b, $a % $b) while $b; $a } sub lcm { $_[0] * $_[1] / gcd(@_) } print gcd(48, 18), lcm(4, 6), gcd(17, 5), "\n";
