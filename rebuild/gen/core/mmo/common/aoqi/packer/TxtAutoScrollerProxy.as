// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   import com.fairygui.GObject;
   import com.fairygui.GTextField;
   import flash.events.Event;
   import flash.text.TextField;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   
   public class TxtAutoScrollerProxy
   {
      
      public static var _instance:TxtAutoScrollerProxy;
      
      private static var scrollerDictionary:Dictionary = new Dictionary(true);
      
      private static var initWidthDictionary:Dictionary = new Dictionary(true);
      
      private static var parentDictionary:Dictionary = new Dictionary(true);
      
      public function TxtAutoScrollerProxy()
      {
         super();
      }
      
      public static function get instance() : TxtAutoScrollerProxy
      {
         if(_instance == null)
         {
            _instance = new TxtAutoScrollerProxy();
         }
         return _instance;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var evt:Event = param1;
         var txts:Array = TxtAutoScrollerProxy.parentDictionary[evt.currentTarget];
         if(txts != null)
         {
            txts.forEach(function(param1:*, ... rest):*
            {
               evt.currentTarget.removeEventListener(Event.REMOVED_FROM_STAGE,onRemovedFromStage);
               delete TxtAutoScrollerProxy.initWidthDictionary[param1];
               var _loc3_:TextFieldAutoScroller = TxtAutoScrollerProxy.scrollerDictionary[param1];
               if(_loc3_ != null)
               {
                  _loc3_.dispose();
                  _loc3_ = null;
               }
               delete TxtAutoScrollerProxy.scrollerDictionary[param1];
            });
         }
         delete TxtAutoScrollerProxy.parentDictionary[evt.currentTarget];
      }
      
      private function checkWidthIsEnough(param1:*) : Boolean
      {
         var _loc2_:Number = Number(TxtAutoScrollerProxy.initWidthDictionary[param1]);
         if(param1 is GTextField)
         {
            return _loc2_ >= GTextField(param1).textWidth || !GTextField(param1).singleLine;
         }
         return _loc2_ >= param1.textWidth || Boolean(param1.multiline);
      }
      
      public function setText(param1:*, param2:String) : void
      {
         var _loc3_:Boolean = TxtAutoScrollerProxy.initWidthDictionary[param1] == null;
         this.init(param1);
         var _loc4_:TextFieldAutoScroller = TxtAutoScrollerProxy.scrollerDictionary[param1];
         _loc4_.setTxt(param2,false);
         this.txtOnEvent(param1,_loc3_);
      }
      
      private function txtOnEvent(param1:*, param2:Boolean) : void
      {
         var _loc3_:Boolean = false;
         var _loc4_:Array = null;
         if(param2)
         {
            if(TxtAutoScrollerProxy.parentDictionary[param1.parent] != null)
            {
               _loc4_ = TxtAutoScrollerProxy.parentDictionary[param1.parent];
               if(_loc4_.indexOf(param1) == -1)
               {
                  _loc4_.push(param1);
               }
            }
            else
            {
               TxtAutoScrollerProxy.parentDictionary[param1.parent] = [param1];
            }
            _loc3_ = false;
            if(param1.parent is GObject)
            {
               _loc3_ = Boolean(param1.parent.onStage);
            }
            else
            {
               _loc3_ = param1.parent.stage != null;
            }
            if(_loc3_)
            {
               param1.parent.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
            }
            else
            {
               param1.parent.addEventListener(Event.ADDED_TO_STAGE,this.onAdd2Stage);
            }
         }
      }
      
      private function onAdd2Stage(param1:Event) : void
      {
         var _loc2_:* = param1.currentTarget;
         _loc2_.removeEventListener(Event.ADDED_TO_STAGE,this.onAdd2Stage);
         _loc2_.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      public function setHtmlText(param1:*, param2:String) : void
      {
         var _loc3_:Boolean = TxtAutoScrollerProxy.initWidthDictionary[param1] == null;
         this.init(param1);
         var _loc4_:TextFieldAutoScroller = TxtAutoScrollerProxy.scrollerDictionary[param1];
         _loc4_.htmlText = param2;
         this.txtOnEvent(param1,_loc3_);
      }
      
      private function init(param1:*) : void
      {
         if(TxtAutoScrollerProxy.initWidthDictionary[param1] == null)
         {
            TxtAutoScrollerProxy.initWidthDictionary[param1] = param1.width;
         }
         if(TxtAutoScrollerProxy.scrollerDictionary[param1] == null)
         {
            TxtAutoScrollerProxy.scrollerDictionary[param1] = new TextFieldAutoScroller(param1);
         }
         else
         {
            this.resetTxtWidth(param1);
         }
      }
      
      private function resetTxtWidth(param1:*) : void
      {
         var _loc2_:Number = NaN;
         if(TxtAutoScrollerProxy.initWidthDictionary[param1] != null)
         {
            _loc2_ = Number(TxtAutoScrollerProxy.initWidthDictionary[param1]);
            if(param1 is TextField)
            {
               param1.width = _loc2_ / param1.scaleX;
            }
            else
            {
               if(!(param1 is GTextField))
               {
                  throw new Error("not support txt type:" + getQualifiedClassName(param1));
               }
               GTextField(param1).width = _loc2_;
            }
         }
      }
   }
}

