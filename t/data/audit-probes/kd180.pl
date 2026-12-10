my %h; @{ $h{a} }{qw(x y)} = (1, 2); print join(',', map { "$_$h{a}{$_}" } sort keys %{ $h{a} }), "\n";
