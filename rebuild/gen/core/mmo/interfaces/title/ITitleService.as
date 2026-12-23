// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.title
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface ITitleService extends IInitService
   {
      
      function showPanel() : void;
      
      function getTitleItemById(param1:int) : TitleItem;
      
      function getTitleItemsWithFilter(param1:int = -1, param2:int = -1, param3:Boolean = false) : Array;
      
      function getMyCurTitleId() : int;
      
      function getMyTitleSprite() : DisplayObject;
      
      function getTitleSpriteById(param1:int) : Sprite;
      
      function chengeMyTitle(param1:int) : void;
      
      function hasGotTitle(param1:int) : Boolean;
   }
}

