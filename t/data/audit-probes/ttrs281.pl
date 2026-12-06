sub c1 { my $v = e0(); } sub e0 { () } my @a = c1(); print scalar(@a), defined $a[0] ? "d" : "u", "\n";
