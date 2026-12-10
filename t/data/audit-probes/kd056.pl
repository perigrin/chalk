sub f { $_[0] = 'Q' } my @a = ('ab'); my %h; f($h{j} = $a[0]); print "$h{j} $a[0]\n";
