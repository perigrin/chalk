my %h = (k => [1]); my @v = values %h; print $v[0] == $h{k} ? "same" : "diff", "\n";
