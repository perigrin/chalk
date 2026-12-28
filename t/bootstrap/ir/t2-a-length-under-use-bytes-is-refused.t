# ABOUTME: `length` under `use bytes` is how long perl keeps the string inside, which T2 does not count:
# ABOUTME: refused by name (the loader keeps the wire's mark), never the count of characters.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

sub t2 ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    binmode $fh; print $fh $src; close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $u = ( $units // [] )->[0] // {};
    return ( !$err && $u->{ok} && ( $u->{path} // '' ) eq 't2' ? $u->{ll} : undef, $err // $u->{path_why} // $u->{err}, $pl );
}

# Chalk::MOP::Class's own die message holds an em dash: B::SoN hands its
# UTF-8 bytes over as characters below 0x100, and `use bytes` counted each

my ( $ll, $why ) = t2(qq{my \$s = "\\x{100}ab"; { use bytes; print length(\$s), "\\n"; }\n});
ok( !defined $ll, 'length under use bytes is not lowered' );
like( $why // '', qr/length under `use bytes`/, 'and the refusal names it' );
( $ll, $why ) = t2(qq{my \$s = "\\x{100}ab"; print length(\$s), "\\n";\n});
ok( defined $ll, 'outside it, it is' ) or diag $why;
done_testing;
