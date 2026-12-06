sub r { my $x = shift; return "t" if $x; (1) x 3 } my @a = r(0); print scalar(@a), "@a\n";
