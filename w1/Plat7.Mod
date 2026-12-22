MODULE Plat7;  (* PLAT 7, BROWSER EDITION (22 Dec 2026, Toor7 W1). Pion: "ma gandeam sa facem toor7 si pixipogo sistem de operare pe pagina
     html". Toor7 is hosted in a web page: the page gives the picture, the finger, the keys, the sound and the files, through the same
     little files as the other windows. It is the Linux edition with other names; the page answers /etc/os-release and the battery.
     A page may not open TCP connections, so there is no net here.  Pion & Claude
   PLAT 7, LINUX EDITION (16 dec 2026, Toor7 F2; was Lin1 in F1: one name for every platform).
   LIN 1 (16 dec 2026, Toor7 F1): Toor7's platform module for Linux (Fedora), as Droid1 is for Android.
     One module per platform (Pion's idea): Toor7 is hosted here too. Linux gives the window (toor7-f1-window.py,
     the same files as Byz7's window: .fb/.in, stare.txt, clock.txt, tcp.txt), and what the platform is comes from
     the system's own files: /etc/os-release, /sys/devices/virtual/dmi/id, /sys/class/power_supply.
     Pion & Claude, 16.12.2026 *)
  IMPORT Clock, File;

  CONST Metal* = 0; Android* = 1; Linux* = 2;

  VAR t0: INTEGER; name, model: ARRAY 48 OF CHAR;

  PROCEDURE Copy(s: ARRAY OF CHAR; VAR d: ARRAY OF CHAR);
    VAR i: INTEGER;
  BEGIN i := 0; WHILE (i < LEN(s)) & (s[i] # 0X) & (i < LEN(d) - 1) DO d[i] := s[i]; INC(i) END; d[i] := 0X
  END Copy;

  PROCEDURE Upper(VAR s: ARRAY OF CHAR);
    VAR i: INTEGER;
  BEGIN i := 0;
    WHILE (i < LEN(s)) & (s[i] # 0X) DO IF (s[i] >= "a") & (s[i] <= "z") THEN s[i] := CHR(ORD(s[i]) - 32) END; INC(i) END
  END Upper;

  PROCEDURE FirstLine(path: ARRAY OF CHAR; VAR s: ARRAY OF CHAR): BOOLEAN;
    VAR h, c, i: INTEGER;
  BEGIN i := 0; h := File.Open(path);
    IF h >= 0 THEN c := File.Read(h);
      WHILE (c >= 32) & (i < LEN(s) - 1) DO s[i] := CHR(c); INC(i); c := File.Read(h) END; File.Close(h)
    END;
    s[i] := 0X
    RETURN i > 0
  END FirstLine;

  PROCEDURE OsRelease;   (* NAME="Fedora Linux" VERSION_ID=44 -> FEDORA LINUX 44 *)
    VAR h, c, i, n: INTEGER; key, val, nm, ver: ARRAY 64 OF CHAR;
  BEGIN
    nm := "LINUX"; ver := ""; h := File.Open("/etc/os-release");
    IF h >= 0 THEN
      c := File.Read(h);
      WHILE c >= 0 DO
        i := 0; WHILE (c >= 0) & (c # ORD("=")) & (c # 10) DO IF i < 63 THEN key[i] := CHR(c); INC(i) END; c := File.Read(h) END; key[i] := 0X;
        n := 0; IF c = ORD("=") THEN c := File.Read(h) END;
        WHILE (c >= 0) & (c # 10) DO IF (c # 34) & (n < 63) THEN val[n] := CHR(c); INC(n) END; c := File.Read(h) END; val[n] := 0X;
        IF c = 10 THEN c := File.Read(h) END;
        IF (key[0] = "N") & (key[1] = "A") & (key[2] = "M") & (key[3] = "E") & (key[4] = 0X) THEN Copy(val, nm)
        ELSIF (key[0] = "V") & (key[7] = "_") & (key[8] = "I") & (key[9] = "D") & (key[10] = 0X) THEN Copy(val, ver)
        END
      END;
      File.Close(h)
    END;
    Copy(nm, name); i := 0; WHILE name[i] # 0X DO INC(i) END;
    IF (ver[0] # 0X) & (i < 40) THEN name[i] := " "; INC(i); n := 0; WHILE (ver[n] # 0X) & (i < 46) DO name[i] := ver[n]; INC(i); INC(n) END; name[i] := 0X END;
    Upper(name)
  END OsRelease;


  PROCEDURE Version*(VAR s: ARRAY OF CHAR); BEGIN Copy("W1", s) END Version;   (* the edition of Toor7 hosted here *)
  PROCEDURE Module*(VAR s: ARRAY OF CHAR); BEGIN Copy("PLAT7 WEB", s) END Module;
  PROCEDURE Host*(VAR s: ARRAY OF CHAR); BEGIN Copy("A WEB PAGE", s) END Host;
  PROCEDURE Me*(VAR s: ARRAY OF CHAR); BEGIN Copy("THIS PAGE", s) END Me;
  PROCEDURE Machine*(VAR s: ARRAY OF CHAR); BEGIN Copy("Toor7 W1 (browser)", s) END Machine;

  PROCEDURE Kind*(): INTEGER;
  BEGIN RETURN Linux
  END Kind;

  PROCEDURE Name*(VAR s: ARRAY OF CHAR);   (* "FEDORA LINUX 44" *)
  BEGIN Copy(name, s)
  END Name;

  PROCEDURE Cpu*(VAR s: ARRAY OF CHAR);
  BEGIN Copy("WEBASSEMBLY", s)
  END Cpu;

  PROCEDURE Model*(VAR s: ARRAY OF CHAR);
  BEGIN Copy(model, s)
  END Model;

  PROCEDURE Uptime*(): INTEGER;
  BEGIN RETURN Clock.Ms() - t0
  END Uptime;

  PROCEDURE Battery*(): INTEGER;   (* -1 = none (a desktop) *)
    VAR s: ARRAY 16 OF CHAR; i, v: INTEGER;
  BEGIN v := -1;
    IF FirstLine("/sys/class/power_supply/BAT0/capacity", s) OR FirstLine("/sys/class/power_supply/BAT1/capacity", s) THEN
      v := 0; i := 0; WHILE (s[i] >= "0") & (s[i] <= "9") DO v := v * 10 + ORD(s[i]) - ORD("0"); INC(i) END
    END
    RETURN v
  END Battery;

  PROCEDURE Charging*(): BOOLEAN;
    VAR s: ARRAY 16 OF CHAR;
  BEGIN RETURN (FirstLine("/sys/class/power_supply/BAT0/status", s) OR FirstLine("/sys/class/power_supply/BAT1/status", s)) & (s[0] = "C")
  END Charging;

  PROCEDURE HasNet*(): BOOLEAN;
  BEGIN RETURN FALSE
  END HasNet;

BEGIN
  t0 := Clock.Ms(); OsRelease;
  IF ~FirstLine("/sys/devices/virtual/dmi/id/product_name", model) THEN model := "PC" END; Upper(model)
END Plat7.
