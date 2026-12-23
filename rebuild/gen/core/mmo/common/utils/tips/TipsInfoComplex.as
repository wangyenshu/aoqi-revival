// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.utils.getQualifiedClassName;
   import mmo.common.utils.effect.appear.AppearEffect;
   
   public class TipsInfoComplex extends TipsInfo
   {
      
      private static const titleColorMap:Array = [uint(16777215),uint(16724736)];
      
      private static const textColorMap:Array = [uint(16763904),uint(16763904)];
      
      private var _messageContent:*;
      
      public function TipsInfoComplex(param1:InteractiveObject, param2:String, param3:*, param4:uint, param5:int, param6:Boolean = false, param7:String = "")
      {
         super(param1,param2,param4,param5,null,TipsRemoveType.STOP_AND_REMOVE,param6,param7);
         this._messageContent = param3;
      }
      
      public function get messageContent() : String
      {
         if(this._messageContent is String)
         {
            return this._messageContent;
         }
         if(this._messageContent is Function)
         {
            return this._messageContent();
         }
         throw new Error("Unsupported messageContent type: " + getQualifiedClassName(this._messageContent));
      }
      
      public function get textColor() : uint
      {
         return textColorMap[this._tipsType];
      }
      
      override public function get titleColor() : uint
      {
         return titleColorMap[this._tipsType];
      }
      
      override public function get resClassName() : String
      {
         return "mmo.common.utils.tips.TipsViewBig_Res";
      }
      
      override public function popUp(param1:DisplayObjectContainer, param2:DisplayObject, param3:int, param4:int, param5:int, param6:int, param7:Function = null) : void
      {
         this._callback = param7;
         this._effect = new AppearEffect(param1,param2,param5,param6,param7);
      }
   }
}

