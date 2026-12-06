use v5.38; use experimental 'class'; class P { field $n = length(__CLASS__); method c { $n } } class Qqq :isa(P) { } say P->new->c, Qqq->new->c;
