sub f { wantarray ? 'L' : 'S' } my %h = (k => f()); my $a = [f()]; my $c = () = f(); print "$h{k} $a->[0] $c\n";
