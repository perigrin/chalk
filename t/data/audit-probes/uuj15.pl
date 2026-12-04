use v5.38; use experimental 'class'; class P { use constant LIM => 3; field $v = LIM + 1; method v { $v } } say P->new->v;
