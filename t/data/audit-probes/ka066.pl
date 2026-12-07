use v5.38; use experimental 'class'; class A { } class Bb :isa(A) { } my $b = Bb->new; say ref($b), " ", ($b isa A ? 1 : 0), ($b isa Bb ? 1 : 0), (A->new isa Bb ? 1 : 0);
