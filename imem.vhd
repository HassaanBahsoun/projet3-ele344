--========================= imem.vhd ============================
-- ELE-343 Conception des syst mes ordin s
-- HIVER 2017, Ecole de technologie sup rieure
-- Auteur : Chakib Tadj, Vincent Trudel-Lapierre, Yves Blaqui re
-- Update: Hachem Bensalem, Janvier 2025
-- =============================================================
-- Description: imem        
-- =============================================================

LIBRARY ieee;
LIBRARY std;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY imem IS -- Memoire d'instructions
  PORT (adresse : IN  std_logic_vector(7 DOWNTO 0); -- Ce signal corresponds au signal PC(9 DOWNTO 2)
                                                    
        data : OUT std_logic_vector(31 DOWNTO 0));
END;  -- imem;

ARCHITECTURE imem_arch OF imem IS

  CONSTANT TAILLE_ROM : positive := 26;  -- taille de la rom (modifier au besoin)
  TYPE romtype IS ARRAY (0 TO TAILLE_ROM) OF std_logic_vector(31 DOWNTO 0);
	
	--Mettre à jour la Rom avec le code machine généré avec MARS et validé par le chargé de laboratoire
CONSTANT Rom : romtype := (
    0  => x"20030001",  -- main: addi $3, $0, 1
    1  => x"20670005",  --       addi $7, $3, 5
    2  => x"00672824",  --       and  $5, $3, $7
    3  => x"00a71022",  --       sub  $2, $5, $7
    4  => x"0043202a",  --       slt  $4, $2, $3
    
    5  => x"10a3000a",  -- To:   beq  $5, $3, next
    6  => x"20000000",  --       NOP
    7  => x"20000000",  --       NOP
    
    8  => x"aca22004",  --       sw   $2, 8196($5)
    9  => x"00e3102a",  --       slt  $2, $7, $3
    10 => x"ac63205f",  --       sw   $3, 8287($3)
    11 => x"8c452060",  --       lw   $5, 8288($2)
    12 => x"20000000",  --       NOP
    13 => x"00a33820",  --       add  $7, $5, $3
    
    14 => x"08000005",  --       j    To
    15 => x"20000000",  --       NOP
    
    16 => x"8ce4205e",  -- next: lw   $4, 8286($7)
    17 => x"8ca32003",  --       lw   $3, 8195($5)
    18 => x"20000000",  --       NOP
    19 => x"00652025",  --       or   $4, $3, $5
    20 => x"8ce22002",  --       lw   $2, 8194($7)
    21 => x"00a7182a",  --       slt  $3, $5, $7
    22 => x"00a23824",  --       and  $7, $5, $2
    23 => x"20620003",  --       addi $2, $3, 3
    
    24 => x"1065ffe7",  --       beq  $3, $5, main
    25 => x"20000000",  --       NOP
    26 => x"20000000",  --       NOP
    
    OTHERS => x"20000000"
  );
BEGIN
  PROCESS (adresse)
  BEGIN
    data <= Rom(to_integer(unsigned((adresse))));
  END PROCESS;
END imem_arch;

