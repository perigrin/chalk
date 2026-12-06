our $g = 1; my $r = \$g; { local $g = 2; print $r == \$g ? "same" : "diff" } print $r == \$g ? "same" : "diff", "\n";
