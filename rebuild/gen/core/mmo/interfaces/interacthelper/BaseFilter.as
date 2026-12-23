// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class BaseFilter
   {
      
      protected var _isWithClose:Boolean;
      
      protected var _resType:int;
      
      protected var _clickCall:Function;
      
      protected var _res:MovieClip;
      
      protected var _x:Number;
      
      protected var _y:Number;
      
      protected var _dispearMov:Boolean;
      
      protected var _showPanelEndFunc:Function;
      
      protected var _disposeFunc:Function;
      
      protected var _container:Sprite;
      
      public function BaseFilter(param1:Boolean, param2:Function, param3:Sprite, param4:Function, param5:Function, param6:int = 0, param7:Boolean = false, param8:Number = 0, param9:Number = 0)
      {
         super();
         this._isWithClose = param1;
         this._clickCall = param2;
         this._container = param3;
         this._showPanelEndFunc = param4;
         this._disposeFunc = param5;
         this._resType = param6;
         this._dispearMov = param7;
         this._x = param8;
         this._y = param9;
      }
      
      protected function getCls() : String
      {
         return null;
      }
      
      protected function getUrl() : String
      {
         return null;
      }
      
      public function showPanel() : void
      {
      }
      
      private function initListener() : void
      {
      }
      
      public function dispose() : void
      {
      }
   }
}

