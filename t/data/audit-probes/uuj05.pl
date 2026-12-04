use v5.38; use experimental 'class'; my %reg; class P { field $x :param; ADJUST { $reg{$x} = $self } method x { $x } } P->new(x => "k"); say join ",", keys %reg; say $reg{k}->x;
