use v5.38; use experimental 'class'; my %reg; class P { field $name :param; ADJUST { $reg{$name} = $self } method name { $name } } P->new(name => "k"); say $reg{k}->name;
