use strict; my $n = [1]; my %c = eval { %$n{"a"} }; print $@ ? "died" : "v", "\n";
