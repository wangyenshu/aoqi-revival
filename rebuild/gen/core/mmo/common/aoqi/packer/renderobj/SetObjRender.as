// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer.renderobj
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.utils.getQualifiedClassName;
   import mmo.common.aoqi.packer.SetResPacker;
   
   public class SetObjRender extends SetObjGRender
   {
      
      public function SetObjRender(param1:SetResPacker)
      {
         super(param1);
      }
      
      override protected function checkMeetSetTheChild(param1:*, param2:*) : Boolean
      {
         var _loc3_:Boolean = param1 is DisplayObjectContainer;
         var _loc4_:Boolean = false;
         if(typeof param2 === "object" && Boolean(param2.hasOwnProperty("child")))
         {
            _loc4_ = param2["child"] is DisplayObjectContainer || param2["child"] is Function;
         }
         else if(param2 is DisplayObject)
         {
            _loc4_ = true;
         }
         return _loc3_ && _loc4_;
      }
      
      override protected function checkMeetSetProperties(param1:*, param2:*) : Boolean
      {
         var _loc4_:* = undefined;
         if(Boolean(param2) && Boolean(param2.hasOwnProperty("title")) && Boolean(param2.hasOwnProperty("content")))
         {
            return false;
         }
         var _loc3_:Boolean = typeof param2 === "object";
         if(!_loc3_)
         {
            return false;
         }
         for(_loc4_ in param2)
         {
            if(!Boolean(param1.hasOwnProperty(_loc4_)))
            {
               return false;
            }
            if(param1 is DisplayObjectContainer)
            {
               if(DisplayObjectContainer(param1).getChildByName(_loc4_) != null)
               {
                  return false;
               }
            }
         }
         return true;
      }
      
      override protected function checkMeetSetVisible(param1:*, param2:*) : Boolean
      {
         return param1 is DisplayObject && typeof param2 === "boolean";
      }
      
      override protected function checkMeetSetArtNum(param1:*, param2:*) : Boolean
      {
         var child:* = param1;
         var value:* = param2;
         var isChildArtNum:Function = function(param1:Sprite):Boolean
         {
            var _loc4_:* = undefined;
            var _loc2_:Number = param1.numChildren;
            if(_loc2_ == 0)
            {
               return false;
            }
            var _loc3_:* = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = param1.getChildAt(_loc3_);
               if(_loc4_ == null || !(_loc4_ is MovieClip) || _loc4_.totalFrames != 10)
               {
                  return false;
               }
               _loc3_++;
            }
            return true;
         };
         return child is Sprite && Boolean(isChildArtNum(child));
      }
      
      override protected function checkMeetSetFrame(param1:*, param2:*) : Boolean
      {
         var child:* = param1;
         var value:* = param2;
         var isFrameMovieClip:Function = function(param1:MovieClip, param2:*):Boolean
         {
            if(getQualifiedClassName(param2) === "int")
            {
               return param1.totalFrames > 1;
            }
            if(typeof param2 === "string")
            {
               return param1.totalFrames > 1 && param1.currentLabels.indexOf(param2) != -1;
            }
            return false;
         };
         return child is MovieClip && Boolean(isFrameMovieClip(child,value));
      }
      
      override protected function checkMeetSetHtmlText(param1:*, param2:*) : Boolean
      {
         var _loc3_:Boolean = typeof param2 === "string" && String(param2).match(/<([a-z][\s\S]*)>.*<\/\1>/i) != null;
         return param1 is TextField && _loc3_;
      }
      
      override protected function checkMeetSetText(param1:*, param2:*) : Boolean
      {
         return param1 is TextField;
      }
      
      override protected function checkMeetSetTips(param1:*, param2:*) : Boolean
      {
         return param1 is InteractiveObject && (typeof param2 === "string" || typeof param2 === "object" && param2.hasOwnProperty("title"));
      }
   }
}

