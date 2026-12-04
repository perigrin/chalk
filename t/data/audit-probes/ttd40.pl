use v5.38; use experimental 'class'; class P { field $x = __CLASS__->dflt; sub dflt { 4 } method x { $x } } say P->new->x;
