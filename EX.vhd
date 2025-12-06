library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use ieee.numeric_std.ALL;

entity EX is
  Port (
    PCinc        : in  std_logic_vector(31 downto 0);
    RD1          : in  std_logic_vector(31 downto 0);
    RD2          : in  std_logic_vector(31 downto 0);
    Ext_Imm      : in  std_logic_vector(31 downto 0);
    func         : in  std_logic_vector(5 downto 0);
    sa           : in  std_logic_vector(4 downto 0); 
    ALUSrc       : in  std_logic;
    ALUOp        : in  std_logic_vector(1 downto 0);
    BranchAdress : out std_logic_vector(31 downto 0);
    ALURes       : out std_logic_vector(31 downto 0);
    Zero         : out std_logic;
    RegDst : in std_logic;
    rd: in std_logic_vector(4 downto 0);
    rt :in std_logic_vector(4 downto 0);
    WA_EX_MEM:out std_logic_vector(4 downto 0)
  );
end EX;

architecture Behavioral of EX is
  signal ALUIn2  : std_logic_vector(31 downto 0);
  signal ALUCtrl  : std_logic_vector(2 downto 0);
  signal alu_res : std_logic_vector(31 downto 0);
begin

  -- mux intrare 2 alu
  ALUIn2 <= RD2 when ALUSrc = '0' else Ext_Imm;

  process(ALUOp, func)
  begin
    case ALUOp is
      when "00" =>  -- lw, sw, addi
        ALUCtrl <= "000";   --add 
      when "01" =>  -- beq, bne
        ALUCtrl <= "100"; --sub
       when "11" =>  -- andi   
         ALUCtrl <= "001"; -- and
       when "10" =>  -- add
           case func is
            when "100000" => ALUCtrl <= "000";  -- add
            when others   => ALUCtrl <= (others => '0');
            end case;
      when others =>
        ALUCtrl <= (others => '0');
    end case;
  end process;

  -- ALU op
  process(ALUCtrl, RD1, ALUIn2)
  begin
    case ALUCtrl is
      when "000" => alu_res <= RD1 + ALUIn2; -- ADD
      when "100" => alu_res <= RD1 - ALUIn2; -- SUB
      when "001" => alu_res <= RD1 and ALUIn2; -- AND
      when others => alu_res <= (others => '0');
    end case;
  end  process;

 
  ALURes <= alu_res;
  Zero <= '1' when alu_res = X"00000000" else '0';
  WA_EX_MEM<= rd when RegDst='1' else rt;
 
  --adresa de branch
  --imediatul extins reprezinta nr de instructiuni care trebuie sarite  
  --e shiftat cu 2 poz la stanga, inmultit cu 4 ,ca sa se sara nr_instr*4  bytes
  --concatenat cu 00 ca sa ramana pe 32 de biti
  BranchAdress <= PCinc +(Ext_Imm(29 downto 0) & "00");

end Behavioral;

