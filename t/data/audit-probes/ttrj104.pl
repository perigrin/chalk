use strict; my $n = {a => 1}; eval { my ($p, $q) = @$n[0, 1] }; print $@ ? "died" : "v", "\n";
