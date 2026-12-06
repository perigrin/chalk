use v5.38; use experimental 'class'; class P { field $c :param = __CLASS__; method c { $c } } class Q :isa(P) { } say P->new->c, Q->new->c, Q->new(c => "x")->c;
