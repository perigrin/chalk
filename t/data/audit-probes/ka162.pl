sub has { my $n = shift; return scalar grep { defined } ( +($n->{items} // [])->@*, $n->{body} // () ) } print has({}), has({ items => [1, 2] }), has({ body => 0 }), "\n";
