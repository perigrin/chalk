my $b = { memo => { a => 1 } }; sub f { local $b->{memo} = { $b->{memo}->%* }; $b->{memo}{b} = 2; join ',', sort keys $b->{memo}->%* } print f(), ' ', join(',', sort keys $b->{memo}->%*), "\n";
