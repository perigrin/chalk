use v5.38; use experimental 'class'; class P { field @l; field %h; ADJUST { @l = (1, 2); $h{k} = scalar @l } method s { "@l$h{k}" } } say P->new->s;
