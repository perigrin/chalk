use strict; print "start\n"; my %h = (a => [1]); my $v = eval { my @c = %{$h{a}}; 1 }; print $v ? "v" : "died", "\n";
