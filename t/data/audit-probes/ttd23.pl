use v5.38; use experimental 'class'; my $log = ""; class P { field %h; ADJUST { $h{a} = 1; $log = join ",", %h } } P->new; say $log;
