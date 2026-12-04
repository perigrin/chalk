use strict; my $n = {a => "s"}; my $v = eval { my %c = %{$n->{a}}; 1 }; print defined $v ? "v" : "died", "\n";
