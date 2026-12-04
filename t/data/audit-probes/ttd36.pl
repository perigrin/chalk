use v5.38; use experimental 'class'; class P { field %h; method set($k, $v) { $h{$k} = $v; $self } method keys { join ",", sort keys %h } } say P->new->set(b => 1)->set(a => 2)->keys;
