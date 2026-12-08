package A { sub new { my $c = shift; bless { kids => [] }, $c } sub kids { $_[0]{kids} } } my $o = A->new; push $o->kids->@*, 'a', 'b'; $o->kids->[0] = 'z'; print join(',', $o->kids->@*), "\n";
