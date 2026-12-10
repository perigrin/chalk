my %h = (list => [{ n => 1 }, { n => 5 }]); $_->{n}++ for @{ $h{list} }; print join(',', map { $_->{n} } @{ $h{list} }), "\n";
