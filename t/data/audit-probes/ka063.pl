use v5.38; use experimental 'class'; class K { sub kind { 'hash_consed' } method k { kind() } } say K->new->k, " ", K::kind();
