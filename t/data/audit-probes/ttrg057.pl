my %h = (k => 1); print \%h == \%h ? "same" : "diff", \$h{k} == \$h{k} ? "same" : "diff", "\n";
