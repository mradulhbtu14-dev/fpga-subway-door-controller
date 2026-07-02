
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_door_control is

generic ( M_sim : integer := 100000000 );

  Port ( 
  
CLK100MHZ, reset : in std_logic;
              SW : in std_logic_vector(15 downto 0);
              AN : out std_logic_vector(7 downto 0);
            sseg : out std_logic_vector(7 downto 0);
             LED : out std_logic_vector(15 downto 0)
    
  );

end top_door_control;

architecture arch of top_door_control is

signal                  slow_blink, fast_blink : std_logic;
signal                                done_sig : std_logic;
signal                           timer_clr_sig : std_logic;
signal                          open_phase_sig : std_logic_vector(1 downto 0);
signal                      disp_sig,timer_sig : std_logic_vector(1 downto 0);
signal                         s_blink,r_blink : std_logic;
signal hex0,hex1,hex2,hex3,hex4,hex5,hex6,hex7 : std_logic_vector(3 downto 0);

begin               

 process(disp_sig)

  begin

    hex0 <= "1111";
    hex1 <= "1111";
    hex2 <= "1111";
    hex3 <= "1111";
    hex4 <= "1111";
    hex5 <= "1111";
    hex6 <= "1111";
    hex7 <= "1111";
  
   case disp_sig is
   
    when "00" => --CLOSED
    
      hex0 <= "0001";  --d
      hex1 <= "0010";  --e
      hex2 <= "1001";  --s
      hex3 <= "0111";  --0
      hex4 <= "0101";  --l
      hex5 <= "0000";  --c

   when "01" => --OPENING
   
      hex0 <= "0011"; --g
      hex1 <= "0110"; --n
      hex2 <= "0100"; --i
      hex3 <= "0110"; --n
      hex4 <= "0010"; --e
      hex5 <= "1000"; --p
      hex6 <= "0111"; --o
      
   when "10" => --OPEN
   
      hex0 <= "0110"; --n
      hex1 <= "0010"; --e
      hex2 <= "1000"; --p
      hex3 <= "0111"; --o
      
   when "11" => --CLOSING
   
      hex0 <= "0011"; --g
      hex1 <= "0110"; --n
      hex2 <= "0100"; --i
      hex3 <= "1001"; --s
      hex4 <= "0111"; --o
      hex5 <= "0101"; --l
      hex6 <= "0000"; --c
      
   when others =>
   
       null;
       
  end case;
  
 end process;
  
fsm_unit : entity work.door_control
 
 port map(
 
      clk => CLK100MHZ,
    reset => reset,
     obst => SW(0),
     done => done_sig,
  s_blink => s_blink,
  r_blink => r_blink,
timer_clr => timer_clr_sig,
timer_sel => timer_sig,
 disp_sel => disp_sig
 
 );
 
timer_unit : entity work.timer
 
 generic map ( M => M_sim )
 
 port map(
 
       clk => CLK100MHZ,
     reset => reset,
 timer_clr => timer_clr_sig,
 timer_sel => timer_sig,
      done => done_sig,
open_phase => open_phase_sig 
     
 );
 
blink_unit : entity work.blink_gen
 
  generic map ( M => M_sim )
 
 port map(
 
       clk => CLK100MHZ,
     reset => reset,
slow_blink => slow_blink,
fast_blink => fast_blink

);
      
disp_unit : entity work.disp_with_hex
 
 port map(
 
           clk => CLK100MHZ,
         reset => reset,
          hex7 => hex7,
          hex6 => hex6,
          hex5 => hex5,
          hex4 => hex4,
          hex3 => hex3,
          hex2 => hex2,
          hex1 => hex1,
          hex0 => hex0,
         dp_in => "11111111",
            an => AN(7 downto 0),
          sseg => sseg
          
          );

LED(0) <= '1'        when disp_sig = "10" and open_phase_sig = "00" else
          slow_blink when disp_sig = "10" and open_phase_sig = "01" and s_blink = '1' else --start slow blinking after 5 secs have passed in the OPEN state 
          fast_blink when disp_sig = "10" and open_phase_sig = "10" and r_blink = '1' else --start fast blinking after 8 secs have passed in the OPEN state
          slow_blink when s_blink = '1' else
          fast_blink when r_blink = '1' else     
          '0';
LED(15 downto 1) <= (others => '0');

end arch;
