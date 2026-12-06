use strict; my %h; my @c = map { $_ } @h{"a", "b"}; print scalar(keys %h), "\n";
