use strict; my %h = (a => [1]); my $v = eval { my %c = %{$h{a}}; 1 }; print defined $v ? "v" : "died", "\n";
