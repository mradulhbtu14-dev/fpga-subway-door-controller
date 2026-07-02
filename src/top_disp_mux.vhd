
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity disp_with_hex is

  Port ( 
  
                                 clk,reset : in std_logic;
   hex7,hex6,hex5,hex4,hex3,hex2,hex1,hex0 : in std_logic_vector (3 downto 0);
                                     dp_in : in std_logic_vector (7 downto 0);
                                        an : out std_logic_vector (7 downto 0);
                                      sseg : out std_logic_vector (7 downto 0)
  
  );
  
end disp_with_hex;

architecture arch of disp_with_hex is

constant N : integer := 18;

signal q_reg, q_next : unsigned (N-1 downto 0);
signal           sel : std_logic_vector (2 downto 0);
signal           hex : std_logic_vector (3 downto 0);
signal            dp : std_logic;

begin


process (clk, reset)

begin

 if reset = '1' then
   
    q_reg <= (others => '0');
    
 elsif (clk'event and clk = '1') then
 
    q_reg <= q_next;
    
 end if;
 
end process;

-- next state logic for the counter

q_next <= q_reg + 1;

-- 2 MSBs of counter to control 4-to-1 multiplexer

sel <= std_logic_vector (q_reg (N-1 downto N-3));

process (sel, hex0, hex1, hex2, hex3, hex4, hex5, hex6, hex7, dp_in)

begin

 case sel is
 
  when "000" =>
  
   an <= "11111110";
  hex <= hex0;
   dp <= dp_in(0);
   
  when "001" =>
  
   an <= "11111101";
  hex <= hex1;
   dp <= dp_in(1);
   
  when "010" =>
  
   an <= "11111011";
  hex <= hex2;
   dp <= dp_in(2);
   
  when "011" =>
  
   an <= "11110111";
  hex <= hex3;
   dp <= dp_in(3);
   
   when "100" =>
   
   an <= "11101111";
  hex <= hex4;
   dp <= dp_in(4);
   
   when "101" =>
   
   an <= "11011111";
  hex <= hex5;
   dp <= dp_in(5);
   
   when "110" =>
   
   an <= "10111111";
  hex <= hex6;
   dp <= dp_in(6);
   
   when others =>
   
   an <= "01111111";
  hex <= hex7;
   dp <= dp_in(7);
   
  end case;
  
 end process;
 
 -- hex-to-7 segment led decoding
 
 with hex select
 
  sseg (6 downto 0) <= 
  
     "1000110" when "0000",   --c
     "0100001" when "0001",   --d
     "0000110" when "0010",   --e
     "0010000" when "0011",   --g
     "1001111" when "0100",   --i
     "1000111" when "0101",   --l
     "0101011" when "0110",   --n
     "1000000" when "0111",   --o
     "0001100" when "1000",   --p
     "0010010" when "1001",   --s
     "1111111" when others;   --blank
    
   sseg(7) <= dp;


end arch;
