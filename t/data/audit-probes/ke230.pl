use v5.38; use experimental 'class'; class P { field $n :param; field $u; ADJUST { ($u = $n) =~ tr/a-z/A-Z/ } method u { $u } } print P->new(n => 'ab')->u, "\n";
