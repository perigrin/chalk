use strict; my $n = {a => 1}; eval { for my $e (@$n[0]) { } }; print $@ ? "died" : "v", "\n";
