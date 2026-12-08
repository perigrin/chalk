my $s = 'a'; my $f = sub { $s .= 'b'; length $s }; my $l = $f->() + $f->(); print "$l $s\n";
