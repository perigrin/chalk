package O { sub new { bless { n => 'z' }, shift } sub n { $_[0]{n} } } package main; my $o = O->new; my $s = <<"E"; print $s;
n=@{[ $o->n ]} h=$o->{n}
E
