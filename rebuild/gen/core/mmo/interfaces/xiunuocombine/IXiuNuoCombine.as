// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.xiunuocombine
{
   import flash.display.MovieClip;
   import mmo.interfaces.IInitService;
   
   public interface IXiuNuoCombine extends IInitService
   {
      
      function isCombineOpen() : Boolean;
      
      function showMainPanel() : void;
      
      function isInActivityTime() : Boolean;
      
      function getBonusContent(param1:int, param2:int = 0) : String;
      
      function getRemainCount() : int;
      
      function setRemainCount(param1:int) : void;
      
      function rollingContent(param1:MovieClip) : void;
      
      function nextOpenTime() : Number;
      
      function playMovie(param1:Function = null) : void;
      
      function getPetTypeStr(param1:int) : String;
      
      function getBuyPetPrice() : int;
      
      function getBuyPetPriceFrame() : int;
      
      function showXiuNuoPetInfo() : void;
   }
}

