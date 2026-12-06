my $f = sub { 1 }; my $g = $f; print $f == $g ? "same" : "diff", "\n";
