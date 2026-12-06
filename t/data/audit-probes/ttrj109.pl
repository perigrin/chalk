use strict; my $n = {a => 1}; my $r = eval { exists $$n[0] }; print $@ ? "died" : "v", "\n";
