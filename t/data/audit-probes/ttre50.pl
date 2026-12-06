use v5.38; use experimental 'class'; class P { field $v :param :reader; } say P->new(v => 3)->v;
