my @fns; for my $op (qw(+ - *)) { push @fns, $op eq "+" ? sub { $_[0] + $_[1] } : $op eq "-" ? sub { $_[0] - $_[1] } : sub { $_[0] * $_[1] } } print join(",", map { $_->(6, 3) } @fns), "\n";
