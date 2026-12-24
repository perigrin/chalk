use v5.42.0; use lib '/home/user/repo/lib'; use Sereal::Decoder (); use Data::Dumper (); use SoN::Verify;
for my $f (@ARGV) { my $j = qx($^X -I/home/user/repo/lib -MO=-q,SoN,sereal,not_package=SoN $f 2>/dev/null); next unless $j =~ /\S/;
  my $res = SoN::Verify::verify(Sereal::Decoder->new->decode($j)); my $v = ref $res eq 'HASH' ? ($res->{violations} // $res) : $res;
  say "$f: ", Data::Dumper->new( [$v] )->Terse(1)->Indent(0)->Sortkeys(1)->Dump =~ s/^(.{300}).*/$1/sr; }
