use v5.38; sub c1($x) { return "t" if $x; () } my @a = (c1(0), c1(1)); say scalar(@a);
