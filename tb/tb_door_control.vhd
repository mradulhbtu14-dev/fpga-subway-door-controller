
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_door_control is
  --Port ( );
end tb_door_control;

architecture arch of tb_door_control is

constant T : time := 20 ns;

signal clk,reset : std_logic;
signal        SW : std_logic_vector (15 downto 0);
signal        AN : std_logic_vector (7 downto 0);
signal      sseg : std_logic_vector (7  downto 0);
signal       LED : std_logic_vector (15 downto 0);

begin

top_unit : entity work.top_door_control

generic map ( M_sim => 5 )       --1 second is now only 5 clock cycles (instead of 100mil clock cycles according to our tick generator)

port map(

           CLK100MHZ => clk,
               reset => reset,
                  SW => SW,
                  AN => AN,
                sseg => sseg,
                 LED => LED
                 
         );
           
--***************
--clock
--***************

 process 

  begin
    
   clk <= '0';
   wait for T/2;
   clk <= '1';
   wait for T/2;
   
  end process;
        
--**********
--initial input
--**********

process

  begin         
                             
   reset <= '1';
  
   SW <= (others => '0');
   
   wait until falling_edge(clk);
   wait until falling_edge(clk);
   
   reset <= '0';
  
   for i in 1 to 101 loop          --run 96 clocks
 
   wait until falling_edge(clk);
     
   end loop;     
           
   SW(0) <= '1';                  --check obst during the closing state which should change to opening
   
   wait until falling_edge(clk);  
   
   SW(0) <= '0';                  --assume the obst is cleared after one clock cycle and the state should return to closing state

  wait;

 end process;
 
end arch;
