use v5.38; use experimental 'class'; class P { field $cnt = 0; ADJUST { $self->inc } method inc { $cnt++ } method cnt { $cnt } } say P->new->cnt;
