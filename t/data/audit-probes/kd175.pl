my %h; $h{a}{b}{c} = 1; $h{a}{d} = 2; print join(',', sort keys %{ $h{a} }), "\n";
