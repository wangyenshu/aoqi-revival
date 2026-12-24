// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.event
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TouchEvent;
   
   public class GTouchEvent extends Event
   {
      
      public static const BEGIN:String = "beginGTouch";
      
      public static const DRAG:String = "dragGTouch";
      
      public static const END:String = "endGTouch";
      
      public static const CLICK:String = "clickGTouch";
      
      private var _stopPropagation:Boolean;
      
      private var _realTarget:DisplayObject;
      
      private var _clickCount:int;
      
      private var _stageX:Number;
      
      private var _stageY:Number;
      
      private var _shiftKey:Boolean;
      
      private var _ctrlKey:Boolean;
      
      private var _touchPointID:int;
      
      public function GTouchEvent(param1:String)
      {
         super(param1,false,false);
      }
      
      public function copyFrom(param1:Event, param2:int = 1) : void
      {
         if(param1 is MouseEvent)
         {
            this._stageX = MouseEvent(param1).stageX;
            this._stageY = MouseEvent(param1).stageY;
            this._shiftKey = MouseEvent(param1).shiftKey;
            this._ctrlKey = MouseEvent(param1).ctrlKey;
         }
         else
         {
            this._stageX = TouchEvent(param1).stageX;
            this._stageY = TouchEvent(param1).stageY;
            this._shiftKey = TouchEvent(param1).shiftKey;
            this._ctrlKey = TouchEvent(param1).ctrlKey;
            this._touchPointID = TouchEvent(param1).touchPointID;
         }
         this._realTarget = param1.target as DisplayObject;
         this._clickCount = param2;
         this._stopPropagation = false;
      }
      
      final public function get realTarget() : DisplayObject
      {
         return this._realTarget;
      }
      
      final public function get clickCount() : int
      {
         return this._clickCount;
      }
      
      final public function get stageX() : Number
      {
         return this._stageX;
      }
      
      final public function get stageY() : Number
      {
         return this._stageY;
      }
      
      final public function get shiftKey() : Boolean
      {
         return this._shiftKey;
      }
      
      final public function get ctrlKey() : Boolean
      {
         return this._ctrlKey;
      }
      
      final public function get touchPointID() : int
      {
         return this._touchPointID;
      }
      
      override public function stopPropagation() : void
      {
         this._stopPropagation = true;
      }
      
      final public function get isPropagationStop() : Boolean
      {
         return this._stopPropagation;
      }
      
      override public function clone() : Event
      {
         var _loc1_:GTouchEvent = new GTouchEvent(type);
         _loc1_._realTarget = this._realTarget;
         _loc1_._clickCount = this._clickCount;
         _loc1_._stageX = this._stageX;
         _loc1_._stageY = this._stageY;
         _loc1_._shiftKey = this._shiftKey;
         _loc1_._ctrlKey = this._ctrlKey;
         _loc1_._touchPointID = this._touchPointID;
         return _loc1_;
      }
   }
}

