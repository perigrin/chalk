sub at { my $s = shift; return $s->{arg_types}->@* if $s->{arg_types}; return } my @a = at({ arg_types => [1, 2] }); my @b = at({}); print scalar(@a), scalar(@b), "\n";
