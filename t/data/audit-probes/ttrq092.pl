sub counter { my $n = shift; return { inc => sub { ++$n }, dec => sub { --$n }, get => sub { $n } } } my $c = counter(5); $c->{inc}->() for 1 .. 3; $c->{dec}->(); print $c->{get}->(), "\n";
