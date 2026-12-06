sub r { my $x = shift; return "t" if $x; @_[0, 1] } my @a = r(0, 5, 6); print scalar(@a), "@a\n";
