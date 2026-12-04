my @l = <DATA>; chomp @l; print scalar(@l), "|$l[0]|$l[-1]|", join("", map { length } @l), "\n";
__END__
first
second line

last
