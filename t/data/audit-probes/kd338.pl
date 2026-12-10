use v5.38; use experimental 'class'; class P { field @l; method m ($v) { s/a/A/ for (@l = ($v, $v)); "@l" } } print P->new->m('ab'), "\n";
