sub c1 { my $x = shift; return "t" if $x == 1; return "v" if $x == 2; () } my @a = map { c1($_) } 0..3; print scalar(@a), "@a\n";
