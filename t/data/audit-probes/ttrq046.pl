sub first_(&@) { my $c = shift; for (@_) { return $_ if $c->() } undef } print first_ { $_ % 2 == 0 } 1, 3, 4, 6; print "\n";
