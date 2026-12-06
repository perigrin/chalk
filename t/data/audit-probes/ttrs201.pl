sub r { my $x = shift; return "t" if $x; wantarray } my @a = r(0); print scalar(@a), "@a\n";
