use strict; my $n = [1]; my @k = ("a"); my @c = eval { @$n{@k} }; print $@ ? "died" : "v", "\n";
