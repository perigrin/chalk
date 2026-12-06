use strict; my $n = {a => {b => 1}}; my @c = eval { @{$n->{a}}[0] }; print $@ ? "died" : "v", "\n";
