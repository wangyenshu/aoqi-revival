// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.gears
{
   import com.fairygui.tween.EaseType;
   import com.fairygui.tween.GTweener;
   
   public class GearTweenConfig
   {
      
      public var tween:Boolean;
      
      public var easeType:int;
      
      public var duration:Number;
      
      public var delay:Number;
      
      internal var _tweener:GTweener;
      
      internal var _displayLockToken:uint;
      
      public function GearTweenConfig()
      {
         super();
         this.tween = true;
         this.easeType = EaseType.QuadOut;
         this.duration = 0.3;
         this.delay = 0;
         this._displayLockToken = 0;
      }
   }
}

