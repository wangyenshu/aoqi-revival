// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the frame of a tip is the 2014 one (library_res/common_res_tips: mmo.common.utils.tips.TipsView, with its code): the live name (TipsView_Res, of the live boot's tips/common_res_tips) is not there, and every tip of the scene scripts threw on it.
package mmo.common.utils.tips
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.utils.Dictionary;
   import mmo.common.utils.effect.popup.PopUpEffect;
   
   public class TipsInfo
   {
      
      private static const USE_DIC:Boolean = true;
      
      private static const titleColorMap:Array = [uint(0),uint(16711680)];
      
      private var _content:InteractiveObject;
      
      private var _contentDic:Dictionary;
      
      protected var _message:String;
      
      protected var _delay:uint;
      
      protected var _tipsType:*;
      
      protected var _showTipsCommand:Class;
      
      protected var _tipsRemoveType:*;
      
      protected var _effect:Object;
      
      protected var _callback:Function;
      
      protected var _usingHtmlColor:Boolean;
      
      protected var _afterShown:Function = null;
      
      protected var _customClassTipsKey:String;
      
      public function TipsInfo(param1:InteractiveObject, param2:String, param3:uint, param4:int, param5:Class = null, param6:int = 1, param7:Boolean = false, param8:String = "")
      {
         super();
         this._message = param2;
         this._delay = param3;
         this._tipsType = param4;
         this._showTipsCommand = param5;
         this._tipsRemoveType = param6;
         this._usingHtmlColor = param7;
         this._customClassTipsKey = param8;
         if(USE_DIC)
         {
            this._contentDic = new Dictionary(true);
            this._contentDic[param1] = "c";
         }
         else
         {
            this._content = param1;
         }
      }
      
      public function get customClassTipsKey() : String
      {
         return this._customClassTipsKey;
      }
      
      public function get content() : InteractiveObject
      {
         return USE_DIC ? this.getContentFromDic() : this._content;
      }
      
      public function get message() : String
      {
         return this._message;
      }
      
      public function get delay() : uint
      {
         return this._delay;
      }
      
      public function get tipsType() : int
      {
         return this._tipsType;
      }
      
      public function get tipsRemoveType() : int
      {
         return this._tipsRemoveType;
      }
      
      public function get showTipsCommand() : Class
      {
         return this._showTipsCommand;
      }
      
      public function get resClassName() : String
      {
         return "mmo.common.utils.tips.TipsView";
      }
      
      public function get titleColor() : uint
      {
         return titleColorMap[this._tipsType];
      }
      
      public function get usingHtmlColor() : Boolean
      {
         return this._usingHtmlColor;
      }
      
      public function get afterShown() : Function
      {
         return this._afterShown;
      }
      
      public function popUp(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:int, param6:int, param7:Function = null) : void
      {
         this._callback = param7;
         this._effect = new PopUpEffect(param1,param2,param3,param4,param5,param6,0.2,this.afterPop);
      }
      
      public function adjustTargetPosition(param1:Number, param2:Number, param3:Number = 0.2) : void
      {
         if(this._effect != null && this._effect is PopUpEffect)
         {
            PopUpEffect(this._effect).adjustTargetPosition(param1,param2,param3);
         }
      }
      
      public function stopPop() : void
      {
         if(this._effect != null)
         {
            this._effect["dispose"]();
            this._effect = null;
         }
         this._callback = null;
      }
      
      protected function afterPop(param1:DisplayObject) : void
      {
         if(this._callback != null)
         {
            this._callback.apply(null,[param1]);
         }
         this.stopPop();
      }
      
      private function getContentFromDic() : InteractiveObject
      {
         var _loc1_:* = undefined;
         for(_loc1_ in this._contentDic)
         {
            if(_loc1_ != null && _loc1_ != "null" && this._contentDic[_loc1_] == "c")
            {
               return _loc1_;
            }
         }
         return null;
      }
   }
}

