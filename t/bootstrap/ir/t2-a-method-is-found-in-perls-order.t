# ABOUTME: A method is looked up through all of a class's parents, in perl's order: depth first, or C3 where the class asks.
# ABOUTME: T2 gave a class only a single parent before its program ran, and knew no C3 and no next::method.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

my $CLASSES = <<'EOC';
package Top   { sub new { my $class = shift; return bless {}, $class } sub m { return 'top' } sub only { return 'only' } }
package Left  { use parent -norequire, 'Top'; }
package Right { use parent -norequire, 'Top'; sub m { return 'right' } sub r { return 'r' } }
EOC

same q{two parents in one use parent} => $CLASSES . <<'EOP';
package Deep { use parent -norequire, 'Left', 'Right'; }
package main; my $d = Deep->new; print join( ' ', $d->m, $d->r, $d->only, Deep->can('r')->(), $d->can('no') ? 1 : 0 ), "\n";
EOP
same q{c3, and a class under one that asks for it} => $CLASSES . <<'EOP';
package Wide  { use mro 'c3'; use parent -norequire, 'Left', 'Right'; }
package Under { use parent -norequire, 'Wide'; }
package main; my $w = Wide->new; my $u = Under->new; print join( ' ', $w->m, $w->only, Wide->can('m')->(), $u->m ), "\n";
EOP
same q{SUPER in a class that asks for c3} => $CLASSES . <<'EOP';
package Both  { use mro 'c3'; use parent -norequire, 'Left', 'Right'; sub m { my $self = shift; return 'both ' . $self->SUPER::m } }
package Under { use parent -norequire, 'Both'; }
package main; print Under->new->m, "\n";
EOP
same q{next::method} => "use mro;\n" . $CLASSES . <<'EOP';
package Next { use parent -norequire, 'Top'; sub m { my $self = shift; return 'next ' . $self->next::method } }
package Both { use parent -norequire, 'Next', 'Right'; }
package main; print Both->new->m, ' ', Next->new->m, "\n";
EOP
same q{next::method where there is no next} => "use mro;\n" . <<'EOP';
package Lone { sub new { return bless {}, shift } sub m { my $self = shift; return $self->next::method } }
package main; eval { Lone->new->m; 1 } or print $@ =~ s/ at .*//sr, "\n";    # (perl names a line of mro.pm)
EOP

# What T2 has no method or sub for is refused by name, and never by a die that an eval takes for perl's.
sub refusal ($src) {
    my ( $fh, $path ) = Chalk::Test::Temp->file('.pl');
    print {$fh} "use v5.42;\n$src";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( $path, inc => [ 'lib', 't/lib' ] );
    return join ' ', $r->{verdict}, $r->{why} // '', $r->{llvm}{err} // '';
}
like refusal(q{open my $in, '<', \'hello'; my $b = ''; say eval { $in->read($b, 5); 1 } ? "read $b" : "died: $@";}),
    qr/refused at run time: a method of a file handle/, 'a method of a file handle';
like refusal(q{no warnings; sub AUTOLOAD { 7 } my $b = f(); *f = sub { 1 }; say $b, f();}), qr/REFUSED.*AUTOLOAD/s, 'a sub that is not there yet, where an AUTOLOAD is';
like refusal(q{my $l; package Conf { BEGIN { $INC{'Conf.pm'} = 1 } sub VERSION { $l = 5; return 1 } } package main; use Conf 1.0 (); say $l;}),
    qr/REFUSED/, 'a VERSION of the program that a use calls';

done_testing;
