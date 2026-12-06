use strict; my $n = [1]; eval { @$n{"a"} = (5) }; print $@ ? "died" : "v", "\n";
