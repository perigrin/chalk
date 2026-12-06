my $f; for (1 .. 2) { my $g = sub { 1 }; print defined $f && $f == $g ? "same" : "first", ";"; $f = $g } print "\n";
