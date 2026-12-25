# ABOUTME: utf8::decode tags well-formed UTF-8 bytes utf8 in place (a coercion, the bytes unchanged); where T2
# ABOUTME: takes bytes a utf8 string is downgraded -- perl's answer to 0xFF, a stop past it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/Sereal/Decoder.pm, a STR_UTF8:
# `utf8::decode($s) or $self->refuse(...)`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
my $s = "caf\xc3\xa9"; my $ok = utf8::decode($s);
print length($s), " ", ord(substr($s, 3, 1)), " [$ok] ", ($s eq "caf\xe9" ? "eq" : "ne"), "\n";
my $t = "a\xc3"; my $k = utf8::decode($t); print length($t), " [", ($k ? 1 : 0), "]\n";
my $u = "abc"; print utf8::decode($u) ? "y" : "n", "$u\n";
my $c = "\xc0\x80"; print utf8::decode($c) ? "y" : "n", length($c), "\n";
EOP
is $r->{verdict}, 'SAME', 'decoded, malformed, ASCII and overlong' or diag $r->{why} // explain $r;

$r = tap(<<'EOP');
my $s = "caf\xc3\xa9"; utf8::decode($s); my %h = ($s => 1);
print exists $h{"caf\xe9"} ? "k" : "-", ($s eq "caf\xe9" ? "e" : "-"), " ", length($s . "x"), " ";
print $s, "|\n";
EOP
is $r->{verdict}, 'SAME', 'a decoded string as a hash key, in eq, joined and printed' or diag $r->{why} // explain $r;

# (a loop whose body decodes a `my` scalar writes no $_: Chalk::Sereal::Decoder's
# hash, `for ( 1 .. $n )` over items that decode)
$r = tap(q{sub w { $_ = "x"; 1 } sub item { my $s = "caf\xc3\xa9"; utf8::decode($s) or die; return $s } my %h; for (1 .. 2) { $h{ item() . $_ } = $_ } print join(",", map { length } sort keys %h), "\n";});
is $r->{verdict}, 'SAME', 'a loop over a range whose body decodes, $_ written elsewhere' or diag $r->{why} // explain $r;

# (of $_: a write of what $_ is an alias of)
for my $t (
    [ 'a map',     'my @o = map { utf8::decode($_); length } @a; print "@o"' ],
    [ 'a foreach', 'my $n = 0; for (@a) { utf8::decode($_); $n += length } print $n' ],
) {
    $r = tap(qq{my \@a = ("\\xc3\\xa9", "a"); $t->[1], " ", length(\$a[0]), "\\n";});
    is $r->{verdict}, 'SAME', "\$_ decoded in $t->[0]: the element is" or diag $r->{why} // explain $r;
}

# CHALK DIFFERS FROM PERL HERE, by design (owner, 2026-12-22): a string
# tagged utf8 already is decoded no further -- a null op, true. (perl
# downgrades it and decodes again: false for this one.)
$r = tap(q{my $s = "caf\xc3\xa9"; utf8::decode($s); print utf8::decode($s) ? "t" : "f", length($s), "\n";});
is $r->{llvm}{out}, "t4\n", 'decoding a decoded string again: a null op' or diag explain $r;

# NEVER WRONG: a character past 0xFF is no byte; a case change of a decoded
# string is by Unicode's rules.
$r = tap(q{my $s = "caf\xc3\xa9"; utf8::decode($s); print -e "/tmp/$s" ? "y\n" : "n\n";});
ok( ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'a decoded string past ASCII as a file name: stopped, loudly' ) or diag explain $r;
$r = tap(q{my $s = "\xe2\x82\xac"; utf8::decode($s); print length($s), "\n";});
ok( $r->{verdict} eq 'REFUSED' || ( $r->{llvm}{err} // '' ) =~ /stopped \(chalk, T2\)/, 'a character past 0xFF: refused or stopped, loudly' ) or diag explain $r;
$r = tap(q{my $s = "\xc3\xa9"; utf8::decode($s); print uc($s) eq "\xc9" ? "upper\n" : "same\n";});
like $r->{llvm}{err}, qr{refused at run time: a case change of a string past ASCII}, 'a case change after a decode: stopped, loudly' or diag explain $r;

done_testing;
