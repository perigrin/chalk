use v5.38; use experimental 'class'; our $TRACE = 0; class T { method t { $main::TRACE ? "on" : "off" } } my $t = T->new; say $t->t, do { local $TRACE = 1; $t->t }, $t->t;
