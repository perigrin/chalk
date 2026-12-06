sub r { my $x = shift; return "t" if $x; @_ } my @a = r(0, 5, 6); print scalar(@a), "@a\n";
