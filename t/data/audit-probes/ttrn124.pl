my $n = "name"; my @l = (1, 2); my %h = (k => "v"); print "$n ${n}s @l[0,1] $l[0] $l[-1] $h{k} $h{'k'} @h{'k'} @{[ scalar @l ]} \$n \@l\n";
