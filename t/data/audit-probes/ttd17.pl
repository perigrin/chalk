use v5.38; use experimental 'class'; my $n = 5; class P { method get { $n } method set($v) { $n = $v } } my $o = P->new; $o->set(8); say $o->get, $n;
