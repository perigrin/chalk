# ABOUTME: A merge of the $1 of two matches, read only where the later one succeeded, is made where the earlier one failed too.
# ABOUTME: Where perl would read a match before both, the program is refused or stopped, and never answers undef.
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

same 'the later match runs only where the earlier one succeeded' => <<'EOP';
use feature 'class'; no warnings;
class Ca { method on { On->new } field $p :reader :param = undef; field $name :param :reader; method site_package { return $p } }
class On { method is_none { 0 } } class Fl { 
  method found ($call) {
    my $name = $call->name; my $on = $call->on; return 0 if $on->is_none;
    my ( $from, $method ) = $name =~ /\A(.*)::([^:]+)\z/s ? ( $1, $2 ) : ( undef, $name );
    my ( $in, $how ) = defined $from && $from =~ /\A(?:(.*)::)?(SUPER|next::method)\z/s ? ( $1 // $call->site_package, $2 ) : ();
    return 'none' if defined $from && !defined $how;
    return ( $in // 'u' ) . '-' . ( $how // 'u' ) . '-' . $method;
  }
}
say Fl->new->found( Ca->new( name => $_, p => 'site' ) ) for 'P::SUPER::m', 'SUPER::m', 'm', 'P::x', 'P::next::method::m';
EOP

# What reads $1 where neither is known to have succeeded.
my $calls = q{"old" =~ /(o)/; say f( $_->@* ) // 'undef' for [ 'a', 1, 'b' ], [ 'z', 1, 'b' ], [ 'z', 0, 'b' ], [ 'a', 0, 'b' ], [ 'a', 1, 'z' ], [ 'z', 1, 'z' ];};
for my $case (
    [ 'after both',         'package On { sub new { bless {}, shift } sub is_none { 0 } } my $on = On->new; sub f ( $x, $c, $y ) { return 0 if $on->is_none; my $k = $x =~ /(a)/; my $j = $c && $y =~ /(b)/; return $1 }' ],
    [ 'after an if',        'package On { sub new { bless {}, shift } sub is_none { 0 } } my $on = On->new; sub f ( $x, $c, $y ) { return 0 if $on->is_none; my $k = $x =~ /(a)/; if ( $x ne "q" ) { my $j = $c && $y =~ /(b)/ } return $1 }' ],
    [ 'in a later ?:',      'package On { sub new { bless {}, shift } sub is_none { 0 } } my $on = On->new; sub f ( $x, $c, $y ) { return 0 if $on->is_none; my $k = $x =~ /(a)/; my $j = $c && $y =~ /(b)/ ? 1 : 0; my $r = $x eq "z" ? $1 : "-"; return $r }' ],
    [ 'where the && failed', 'package On { sub new { bless {}, shift } sub is_none { 0 } } my $on = On->new; sub f ( $x, $c, $y ) { return 0 if $on->is_none; my $k = $x =~ /(a)/; return $c && $y =~ /(b)/ ? "yes" : $1 }' ],
) {
    my ( $name, $src ) = $case->@*;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print {$fh} "use v5.42;\n$src\n$calls\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    my $said = "$r->{why} " . ( $r->{llvm}{err} // '' );
    ok( $r->{verdict} eq 'SAME' || $r->{verdict} eq 'REFUSED' || $said =~ /a capture read where its match/, "$name: right, or refused by name" )
        or diag "$said\nT2: $r->{llvm}{out}\nperl: $r->{perl}{out}";
    note "$name: $r->{verdict} $said";
}

done_testing;
