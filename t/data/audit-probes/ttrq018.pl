for my $n (qw(aa bb)) { no strict "refs"; *{"get_$n"} = sub { $_[0]{$n} } } my $o = {aa => 1, bb => 2}; print get_aa($o), get_bb($o), "\n";
