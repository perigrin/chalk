my $f = sub { 1 }; my %h = (a => $f); print $h{a} == $f ? "same" : "diff", "\n";
