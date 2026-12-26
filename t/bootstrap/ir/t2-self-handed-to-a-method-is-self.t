# ABOUTME: `$o->below($self)`: a method's $self handed straight to a call is the invocant,
# ABOUTME: with and without a closure that captures it, twice, in a loop, and to a plain sub.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

for my $case (    # a method of T, and what the program prints
    [ q{method up ($o) { return $o->below($self) }}, q{my $t = T->new(name => 3); print $t->up( T->new(name => 4) ), $t->up($t)} ],
    [ q{method up ($o) { return $o->below($self) if $o->below($self) ne "33"; return ref $self }}, q{my $t = T->new(name => 3); print $t->up( T->new(name => 4) ), $t->up($t)} ],
    [ q{method up () { return main::named($self) . main::named($self) }}, q{print T->new(name => 3)->up, T->new(name => 4)->up} ],
    [ q{method up (@o) { my $s = ""; for my $o (@o) { $s .= $o->below($self) } return $s }}, q{print T->new(name => 3)->up( map { T->new(name => $_) } 5 .. 7 )} ],
    [ q{method up ($o) { my $f = sub { return $self->name . $o->below($self) }; return $f->() . $o->below($self) }}, q{print T->new(name => 3)->up( T->new(name => 4) )} ],
    [ q{method up ($n) { return $n ? $self->name . $self->down( $self, $n - 1 ) : "." } method down ($o, $n) { return $o->up($n) }}, q{print T->new(name => 3)->up(3)} ],
) {
    my ( $method, $print ) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh <<"PROGRAM";
use v5.42; use experimental 'class'; no warnings;
sub named (\$x) { return ref \$x ? \$x->name : "none" }
class T { field \$name :param :reader; method below (\$of) { return \$of->name . \$name } $method }
$print, "\\n";
PROGRAM
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $method ) or diag $r->{why};
}

done_testing;
