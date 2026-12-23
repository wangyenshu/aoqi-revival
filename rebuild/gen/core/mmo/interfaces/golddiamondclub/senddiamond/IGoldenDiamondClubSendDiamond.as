// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondclub.senddiamond
{
   import mmo.interfaces.IService;
   
   public interface IGoldenDiamondClubSendDiamond extends IService
   {
      
      function showIndexPanel(param1:int, param2:String, param3:String) : void;
      
      function showSendFlowerDiamond() : void;
      
      function showGainFlowerDiamond(param1:int, param2:String, param3:String) : void;
      
      function showPackDiamond(param1:int, param2:String, param3:String) : void;
      
      function gainPackDiamond(param1:int, param2:String, param3:String, param4:int, param5:Function = null) : void;
   }
}

