with Ada.Direct_IO;
with Ada.Sequential_IO;
with Ada.Text_IO;
with Ada.Float_Text_IO; use Ada.Float_Text_IO;
with Ada.Numerics.Discrete_Random;
with Ada.Numerics.Elementary_Functions; use Ada.Numerics.Elementary_Functions;
procedure Main is
   type String16 is array(1..16) of Character;
   type rec is record
      key: String16;
      i_hash: Integer;
      num_probes: Integer;
   end record;
   empty: String16 := ('E', 'm', 'p', 't', 'y', ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ');  -- Ensure empty is "Empty"
   package IIO is new Ada.Text_IO.Integer_IO(Integer);
   use IIO;
   Lprobes11,Lprobes12,Lprobes21, Lprobes22,Rprobes11,Rprobes12,Rprobes21, Rprobes22:integer:=0;
   Lmin11,Lmin12,Lmin21,Lmin22,Rmin11,Rmin12,Rmin21,Rmin22: integer:=0;
   Lmax11,Lmax12,Lmax21,Lmax22,Rmax11,Rmax12,Rmax21,Rmax22:integer:=0;
   package IO_Direct is new Ada.Direct_IO(rec);
   use IO_Direct;
   f1,f2: File_Type;
   load_fac: float;-- from File_Type in Direct_IO
   L_theor: float;
   R_theor: float;
   rec1: rec;
   tempRec: rec;
   HA: Integer;
   P: Integer;
   File2: Ada.Text_IO.File_Type;
   type Byte_Array is array (1 .. 16) of Character;  -- Buffer for data
   package Line_IO is new Ada.Sequential_IO (Byte_Array);
   File : Line_IO.File_Type;
   Buffer : Byte_Array;
   Line : String(1 .. 100);
   Line_Length : Integer := 0;
   Char : Character;
   Line_Count : Integer := 0;
   Skip_First_Line : Boolean := true;
   hashAddr: Integer;
   subtype Random_Range is Integer range 1 .. 100;
   type String_Array is array (1 .. 26) of String(1 .. 100);
   first_25: String_Array :=(others =>(others => ' '));
   package R is new
   Ada.Numerics.Discrete_Random (Random_Range);
   use R;
   L: Positive_Count;
   G : Generator;
   X : Random_Range;
   avg1,avg2,avg3, avg4:integer:=0;
begin
   load_fac:=25.0/100.0;
   L_theor:=(1.0/2.0)*(1.0+(1.0/(1.0-load_fac)));
   R_theor:=-1.0 / load_fac * Log(1.0 - load_fac);
   for e in 1 .. 2 loop
         Line_Count := 0;
      Line_Length := 0;
      Skip_First_Line := true;
      Create(f1, Inout_File, "RelativeFile" & Integer'Image(e));
      rec1.i_hash := 0;
      rec1.key := empty;
      rec1.num_probes := 0;
      for pt in Positive_Count range 1 .. 100 loop
         Write(f1, rec1, pt);
      end loop;
      Close(f1);
      Open(f1, Inout_File, "RelativeFile" & Integer'Image(e));
      for pt in Positive_Count range 1 .. 100 loop
         Read(f1, rec1, pt);
         P := Integer(pt);
         IIO.Put(P, 3);
         Ada.Text_IO.Put("  ");
         for J in 1 .. 16 loop
            Ada.Text_IO.Put(rec1.key(J));
         end loop;
         IIO.Put(rec1.i_hash);
         IIO.Put(rec1.num_probes);
         Ada.Text_IO.New_Line;
      end loop;
      Close(f1);
      Line_IO.Open(File => File, Mode => Line_IO.In_File, Name => "Words200D16.txt");
      loop
         -- Check if 76 lines have been processed
         if Line_Count > 75 then
            exit;  -- Stop reading after 76 lines
         end if;
         -- Attempt to read a chunk of data into the buffer
         Line_IO.Read(File => File, Item => Buffer);
         -- Check for EOF and adjust the read size if needed
         if Line_IO.End_Of_File(File) then
            exit;
         end if;
         -- Process the buffer, checking for newlines
         for I in 1 .. 16 loop  -- Process each character in the buffer
            Char := Buffer(I);
            -- If we encounter a newline, treat it as the end of the line
            if Char = Character'Val(10) then  -- ASCII value 10 is newline '\n'
               if Line_Length > 0 then
                  -- Skip the first line
                  if Skip_First_Line then
                     Skip_First_Line := False;  -- Skip flag is turned off after the first line
                  else
                      --Ada.Text_IO.Put_Line(Line(1 .. Line_Length));
                     if e /= 2 then

               HA :=( abs((Character'Pos(Line(1))) / 128 * 128) -- burris hashing algorithm
               + abs((Character'Pos(Line(5)) + Character'Pos(Line(7))) * 5 / 2**9)
               + abs((Character'Pos(Line(11))) / 128));
                     else
                        for o in Line'Range loop -- my hashing algorithm
                          HA := ((HA * 31 + Character'Pos(Line(o))) mod 87)+1;
                        end loop;
                     -- HA:= Positive_Count(HA2);
                        end if;
                    P := Integer(HA);
                     Ada.Text_IO.New_Line;
                     hashAddr := (HA mod 100) + 1;  -- Ensure hashAddr is in the range 1 to 100
                     if Line_Length > 16 then
                        for J in 1 .. 16 loop
                           rec1.key(J) := Line(J);
                        end loop;
                     else
                        for J in 1 .. Line_Length loop
                           rec1.key(J) := Line(J);
                        end loop;
                        for J in (Line_Length + 1) .. 16 loop
                           rec1.key(J) := ' ';  -- Pad with spaces
                        end loop;
                     end if;
                     rec1.i_hash := Integer(hashAddr);
                     rec1.num_probes := 0;

                     -- Handle collisions using linear probing
                     Open(f1, Inout_File, "RelativeFile" & Integer'Image(e));
                     loop
                        Read(f1, tempRec, Positive_Count(hashAddr));
                        if tempRec.key = empty then
                           Write(f1, rec1, Positive_Count(hashAddr));
                           exit;
                        else
                           hashAddr := (hashAddr mod 100) + 1; -- Ensure hashAddr stays in the range 1 to 100
                           rec1.num_probes := rec1.num_probes + 1;
                        end if;
                     end loop;
                     Close(f1);
                     Ada.Text_IO.New_Line(2);
                  end if;
                  Line_Length := 0;  -- Reset line length for the next line
                  Line_Count := Line_Count + 1;  -- Increment the line count
               end if;
           else
               -- Add the character to the current line
               if Line_Length < Line'Length then
                  Line_Length := Line_Length + 1;
                  Line(Line_Length) := Char;
               else
                  -- Handle the case where Line_Length exceeds the bounds
                  Ada.Text_IO.Put_Line("Line length exceeded bounds.");
                  exit;
               end if;
            end if;
         end loop;
      end loop;
      Line_IO.Close(File);
      Open(f1, Inout_File, "RelativeFile" & Integer'Image(e));
      for pt in Positive_Count range 1 .. 100 loop
         Read(f1, rec1, pt);
         P := Integer(pt);
         IIO.Put(P, 3);
         Ada.Text_IO.Put("  ");
         for J in 1 .. 16 loop
            Ada.Text_IO.Put(rec1.key(J));
         end loop;
         IIO.Put(rec1.i_hash);
         IIO.Put(rec1.num_probes);
         Ada.Text_IO.New_Line;
      end loop;
      Close(f1);
       Line_Count := 0;
      Line_Length := 0;
      Skip_First_Line := true;
    Line_IO.Open(File => File, Mode => Line_IO.In_File, Name => "Words200D16.txt");
for J in Line'Range loop
   Line(J) := ' ';
end loop;
loop
   if Line_Count > 75 then
      exit;
   end if;
   Line_IO.Read(File => File, Item => Buffer);
   for I in 1 .. 16 loop
      Char := Buffer(I);
      if Char = Character'Val(10) then
         if Line_Length > 0 then
            if Skip_First_Line then
               Skip_First_Line := False;
            else
               Ada.Text_IO.Put_Line("Processing Line: " & Line(1 .. Line_Length));
Open(f1, Inout_File, "RelativeFile" & Integer'Image(e));
               for pt in Positive_Count range 1 .. 100 loop
                        Read(f1, rec1, pt);
                        declare
   Converted_Key : String(1..16);
            begin
               for J in 1..16 loop

                  Converted_Key(J) := rec1.key(J);
   end loop;
   if Converted_Key /= Line(1..16) then -- searches for key
                  null;
                           else
   if e = 1 then -- calculates the statistics for linear probing
         avg1:=avg1+rec1.num_probes;
   if Line_Count <= 25 then
      Lprobes11 := Lprobes11 + rec1.num_probes;
      if Lmin11 > rec1.num_probes then
         Lmin11 := rec1.num_probes;
      end if;
      if Lmax11 < rec1.num_probes then
         Lmax11 := rec1.num_probes;
      end if;
   elsif Line_Count > 50 then
      Lprobes12 := Lprobes12 + rec1.num_probes;
      if Lmin12 > rec1.num_probes then
         Lmin12 := rec1.num_probes;
      end if;
      if Lmax12 < rec1.num_probes then
         Lmax12 := rec1.num_probes;
      end if;
   end if;
     elsif e = 2 then
      avg2:=avg2+rec1.num_probes;
   if Line_Count <= 25 then
      Lprobes21 := Lprobes21 + rec1.num_probes;
      if Lmin21 > rec1.num_probes then
         Lmin21 := rec1.num_probes;
      end if;
      if Lmax21 < rec1.num_probes then
         Lmax21 := rec1.num_probes;
      end if;
   elsif Line_Count > 50 then
      Lprobes22 := Lprobes22 + rec1.num_probes;
      if Lmin22 > rec1.num_probes then
         Lmin22 := rec1.num_probes;
      end if;
      if Lmax22 < rec1.num_probes then
         Lmax22 := rec1.num_probes;
      end if;
   end if;
end if;
                                    exit;
                           end if;
                        end;
                     end loop;close(f1);
            end if;
            for J in Line'Range loop
            Line(J) := ' ';
            end loop;
            Line_Length := 0;
            Line_Count := Line_Count + 1;
         end if;
      else

         if Line_Length < Line'Length then
            Line_Length := Line_Length + 1;
            Line(Line_Length) := Char;
         else

null;
            exit;
         end if;
      end if;
   end loop;
end loop;

      Line_IO.Close (File);

     end loop;

  --randon probing
   for t in 3..4 loop
   Line_Count := 0;
Line_Length := 0;
Skip_First_Line := False;
Create(f2, Inout_File, "RelativeFile" & integer'Image(t));
   rec1.i_hash := 0;
   rec1.key := empty;
   rec1.num_probes := 0;

for pt in Positive_Count range 1..100 loop
      Write(f2, rec1, pt);
      end loop;
Close(f2);
Open(f2, Inout_File, "RelativeFile" & integer'Image(t));
for pt in Positive_Count range 1..100 loop
      Read(f2, rec1, pt);
      P := Integer(pt);  --
      IIO.Put(P, 3);
      Ada.Text_IO.Put("  ");

      for J in 1..16 loop
         Ada.Text_IO.Put(rec1.key(J));
      end loop;
      IIO.Put(rec1.i_hash);
      IIO.Put(rec1.num_probes);
      Ada.Text_IO.New_Line;
      end loop;
      Ada.Text_IO.New_Line(2);
   Line_IO.Open(File => File, Mode => Line_IO.In_File, Name => "Words200D16.txt");
   loop
      if Line_Count >= 76 then
         exit;
      end if;
         if Line_Count = 76 then

            exit;

            end if;
      Line_IO.Read(File => File, Item => Buffer);
         if Line_IO.End_Of_File(File) then
         exit;
      end if;
      for I in 1 .. 16 loop
         Char := Buffer(I);
         if Char = Character'Val(10) then
            if Line_Length > 0 then
               if Skip_First_Line then
                  Skip_First_Line := False;
                  else
                 if t /= 4 then
                  HA :=( abs((Character'Pos(Line(1))) / 128 * 128) --Burris hashing algorithm
                       + abs((Character'Pos(Line(5)) + Character'Pos(Line(7))) * 5 / 2**9)
                       + abs((Character'Pos(Line(11))) / 128));
                     else
                         for o in Line'Range loop -- my hashing algorithm

                          HA := ((HA * 31 + Character'Pos(Line(o))) mod 87)+1;
                        end loop;
                        end if;
                  Reset (G);

                  X := Random (G);
                  L:=Positive_Count(X);
                  hashAddr:=(HA + X) mod 100+1;
                     if Line_Length > 16 then
                     for J in 1..16 loop
                        rec1.key(J) := Line(J);
                     end loop;
                  else
                     for J in 1..Line_Length loop
                        rec1.key(J) := Line(J);
                     end loop;
                     for J in (Line_Length + 1)..16 loop
                        rec1.key(J) := ' ';
                     end loop;
                  end if;
                  rec1.i_hash := Integer(hashAddr);
                  rec1.num_probes:=0;
                  loop
                     Read(f2, tempRec, Positive_Count(hashAddr));
                     if tempRec.key = empty then
                        Write(f2, rec1, Positive_Count(hashAddr));
                        exit;
                     else
                         Reset (G);
                        X := Random (G);
                        L:=Positive_Count(X);
                        hashAddr := (hashAddr + X) mod 100 + 1;
                        rec1.num_probes:= rec1.num_probes + 1;
                     end if;
                  end loop;
    end if;
               Line_Length := 0;
               Line_Count := Line_Count + 1;
            end if;
         else
            if Line_Length < Line'Length then
               Line_Length := Line_Length + 1;
               Line(Line_Length) := Char;
            else
null;
               exit;
            end if;
         end if;
      end loop;
   end loop;
   for pt in Positive_Count range 1..100 loop
      Read(f2, rec1, pt);
      P := Integer(pt);
      IIO.Put(P, 3);
      Ada.Text_IO.Put("  ");
      for J in 1..16 loop
         Ada.Text_IO.Put(rec1.key(J));
      end loop;
      IIO.Put(rec1.i_hash);
      IIO.Put(rec1.num_probes);
         Ada.Text_IO.New_Line;

      end loop;
      Ada.Text_IO.New_Line(2);
      Close(f2);


      Line_IO.Close (File);
    Line_Count := 0;
      Line_Length := 0;
      Skip_First_Line := true;
    Line_IO.Open(File => File, Mode => Line_IO.In_File, Name => "Words200D16.txt");
for J in Line'Range loop
   Line(J) := ' ';
end loop;
loop
   if Line_Count > 75 then
      exit;
   end if;
   Line_IO.Read(File => File, Item => Buffer);
   for I in 1 .. 16 loop  --
      Char := Buffer(I);
      if Char = Character'Val(10) then
         if Line_Length > 0 then
            if Skip_First_Line then
               Skip_First_Line := False;
            else
null;

Open(f2, Inout_File, "RelativeFile" & Integer'Image(t));
               for pt in Positive_Count range 1 .. 100 loop

                        Read(f2, rec1, pt);
                        declare
   Converted_Key : String(1..16);
            begin
               for J in 1..16 loop

                  Converted_Key(J) := rec1.key(J);
   end loop;
   if Converted_Key /= Line(1..16) then -- searches for key
                  null;
                           else
   if t = 3 then
     avg3:=avg3+rec1.num_probes; -- calculates statistics for Random probing
   if Line_Count <= 25 then
      Rprobes11 := Rprobes11 + rec1.num_probes;
      if Rmin11 > rec1.num_probes then
         Rmin11 := rec1.num_probes;
      end if;
      if Rmax11 < rec1.num_probes then
         Rmax11 := rec1.num_probes;
      end if;
   elsif Line_Count > 50 then
      Rprobes12 := Rprobes12 + rec1.num_probes;
      if Rmin12 > rec1.num_probes then
         Rmin12 := rec1.num_probes;
      end if;
      if Rmax12 < rec1.num_probes then
         Rmax12 := rec1.num_probes;
      end if;
   end if;
   elsif t = 4 then
    avg4:=avg4+rec1.num_probes;
   if Line_Count <= 25 then
      Rprobes21 := Rprobes21 + rec1.num_probes;
      if Rmin21 > rec1.num_probes then
         Rmin21 := rec1.num_probes;
      end if;
      if Rmax21 < rec1.num_probes then
         Rmax21 := rec1.num_probes;
      end if;
   elsif Line_Count > 50 then
      Rprobes22 := Rprobes22 + rec1.num_probes;
      if Rmin22 > rec1.num_probes then
         Rmin22 := rec1.num_probes;
      end if;
      if Rmax22 < rec1.num_probes then
         Rmax22 := rec1.num_probes;
      end if;
   end if;
end if;
                                    exit;
                           end if;
                        end;

                     end loop;close(f2);
            end if;
            for J in Line'Range loop
               Line(J) := ' ';
            end loop;

            Line_Length := 0;
            Line_Count := Line_Count + 1;
         end if;
      else

         if Line_Length < Line'Length then
            Line_Length := Line_Length + 1;
            Line(Line_Length) := Char;
         else
            Ada.Text_IO.Put_Line("Line length exceeded bounds.");
                  exit;
         end if;
      end if;
   end loop;
      end loop;Ada.Text_IO.New_Line(3);
      Line_IO.Close(File);
   end loop; -- outputs information to tables
   Ada.Text_IO.Create(File2,Ada.Text_IO.Out_File,"Output.txt");
   Ada.text_IO.Set_Output(File2);
   Ada.Text_IO.Put("           "); Ada.Text_IO.Put("| Burris Hash Linear ")
   ;Ada.Text_IO.Put("|   My Hash Linear   ")
   ;Ada.Text_IO.Put("| Burris Hash Random ");Ada.Text_IO.Put("|   My Hash Random   |");
   Ada.Text_IO.New_Line;
   Ada.Text_IO.Put("First 25   ");Ada.Text_IO.Put("| First 25 | last 25 |");
   Ada.Text_IO.Put(" First 25 | last 25 |");
   Ada.Text_IO.Put(" First 25 | last 25 |");Ada.Text_IO.Put(" First 25 | last 25 |");
   Ada.Text_IO.New_Line;
   ada.Text_IO.put("Min Probe  ");Ada.Text_IO.Put_Line("|    " & Integer'image(Lmin11) & "    |   "
              & Integer'image(Lmin12) & "    |   " & Integer'image(Lmin21) & "     |   "
              & Integer'image(Lmin22) & "    |" & "    "& Integer'image(Rmin11)
              & "    |   " & Integer'image(rmin12) & "    |   " & Integer'image(Rmin21)
              & "     |   " & Integer'image(Rmin22) & "    |");
   Ada.Text_IO.Put("Max        ");Ada.Text_IO.Put_Line("|  " & Integer'image(Lmax11) & "     |   "
              & Integer'image(Lmax12) & "   |   " & Integer'image(Lmax21) & "    |   "
              & Integer'image(Lmax22) & "   |" & "    " & Integer'image(Rmax11) & "   |   "
              & Integer'image(rmax12) & "   |   " & Integer'image(Rmax21) & "    |   "
              & Integer'image(Rmax22) & "   |");Ada.Text_IO.New_Line;Ada.Text_IO.New_Line;
   Ada.Text_IO.Put("Average    ");Ada.Text_IO.Put_Line("|    " & Integer'image(Lprobes11/25) & "    |   "
               & Integer'image(Lprobes12/25) & "    |   " & Integer'image(Lprobes21/25) & "     |   "
               & Integer'image(Lprobes22/25) & "    |" & "    " & Integer'image(Rprobes11/25)
               & "    |   " & Integer'image(rprobes12/25) & "    |   "
               & Integer'image(Rprobes21/25) & "     |   " & Integer'image(Rprobes22/25) & "    |");
   Ada.Text_IO.Put("Theoretical");
   Ada.Text_IO.Put("| ");Ada.Float_Text_IO.Put(L_theor, Aft => 2, Exp => 0);Ada.Text_IO.Put("    |");
   Ada.Float_Text_IO.Put(L_theor, Aft => 2, Exp => 0);
   Ada.Text_IO.Put("    |");Ada.Float_Text_IO.Put(L_theor, Aft => 2, Exp => 0); Ada.Text_IO.Put("     |");
   Ada.Float_Text_IO.Put(L_theor, Aft => 2, Exp => 0);Ada.Text_IO.Put("    |  ");
   Ada.Float_Text_IO.Put(R_theor, Aft => 2, Exp => 0); Ada.Text_IO.Put("   |   ");
   Ada.Float_Text_IO.Put(R_theor, Aft => 2, Exp => 0);Ada.Text_IO.Put(" |");
   Ada.Float_Text_IO.Put(R_theor, Aft => 2, Exp => 0); Ada.Text_IO.Put("     | ");
   Ada.Float_Text_IO.Put(R_theor, Aft => 2, Exp => 0);Ada.Text_IO.Put("   | ");
   Ada.Text_IO.New_Line(3);
   Ada.Text_IO.Put("                 "); Ada.Text_IO.Put("| Burris Hash Linear ");
   Ada.Text_IO.Put("|   My Hash Linear   ");
   Ada.Text_IO.Put("| Burris Hash Random ");Ada.Text_IO.Put("|   My Hash Random   |");
   Ada.Text_IO.New_Line;
   Ada.Text_IO.put("Average All Keys"); Ada.Text_IO.Put_Line(" |       " & Integer'image(avg1)
                          & "        |       " & integer'image(avg2) & "         |         "
                          & integer'image(avg3) & "        |         "
                          & integer'image(avg4) & "        |");
   Ada.Text_IO.New_Line(3);
   Ada.Text_IO.Close(File2);
   Ada.Text_IO.Create(File2,Ada.Text_IO.Out_File,"Output2.txt");
   Ada.text_IO.Set_Output(File2);
   for I in 1..2 loop
      Open(f1, Inout_File, "RelativeFile" & integer'Image(I));
 Ada.Text_IO.Put_Line("H address   key               original address   final address  # of probes");
for pt in Positive_Count range 1..100 loop
      Read(f1, rec1, pt);
      P := Integer(pt);
      IIO.Put(P, 3);
      Ada.Text_IO.Put("  ");
         Ada.Text_IO.Put("       ");
         for J in 1..16 loop
         Ada.Text_IO.Put(rec1.key(J));
      end loop;
         IIO.Put(rec1.i_hash);
         Ada.Text_IO.Put("                ");
         IIO.Put(P, 3);
      IIO.Put(rec1.num_probes);
         Ada.Text_IO.New_Line;
      end loop;
      close(f1);
      Ada.Text_IO.New_Line(2);
      end loop;
      for k in 1..2 loop
  Open(f2, Inout_File, "RelativeFile" & integer'Image(k));
 Ada.Text_IO.Put_Line("H address   key               original address   final address  # of probes");
for pt in Positive_Count range 1..100 loop
      Read(f2, rec1, pt);
      P := Integer(pt);
      IIO.Put(P, 3);
      Ada.Text_IO.Put("  ");
         Ada.Text_IO.Put("       ");
         for J in 1..16 loop
         Ada.Text_IO.Put(rec1.key(J));
      end loop;
         IIO.Put(rec1.i_hash);
         Ada.Text_IO.Put("                ");
         IIO.Put(P, 3);
      IIO.Put(rec1.num_probes);
         Ada.Text_IO.New_Line;
      end loop;
      close(f2);
         Ada.Text_IO.New_Line(2);
         end loop;
   end Main;
