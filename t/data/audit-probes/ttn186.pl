use strict; my $n = ["s"]; my $v = eval { my @c = @{$n->[0]}; 1 }; print defined $v ? "v" : "died", "\n";
