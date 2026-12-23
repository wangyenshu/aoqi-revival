// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IService;
   
   public interface ITaskHelper extends IService
   {
      
      function regActionFun(param1:String, param2:Function, param3:Array = null, param4:* = null) : Boolean;
      
      function regTaskUpdateFun(param1:String, param2:Function, param3:Array = null, param4:* = null) : Boolean;
      
      function rmTaskUpdateFun(param1:String) : Boolean;
      
      function regTaskFinishFun(param1:int, param2:Function, param3:Array = null, param4:* = null) : Boolean;
      
      function rmTaskFinishFun(param1:int) : Boolean;
      
      function rmActionFun(param1:String) : Boolean;
      
      function playMovie(param1:MovieClip, param2:Function = null, param3:Number = Infinity, param4:Number = Infinity, param5:Boolean = true, param6:Array = null, param7:* = null, param8:Boolean = false) : void;
      
      function playMovieWithChangeLayer(param1:MovieClip, param2:Function = null, param3:Number = Infinity, param4:Number = Infinity, param5:Boolean = true, param6:Array = null, param7:* = null) : void;
      
      function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void;
      
      function lockScreenExceptRectangle(param1:Point, param2:Number, param3:Number, param4:Number = 0, param5:Sprite = null, param6:Sprite = null) : void;
      
      function removeLockScreenExceptRectangle() : void;
      
      function fightWithTaskPet(param1:int, param2:String = null, param3:Function = null, param4:Function = null, param5:Function = null, param6:Array = null, param7:Function = null) : void;
      
      function sceneInitFun(param1:Function, param2:* = null, param3:Array = null) : void;
      
      function playTaskCartoonMovie(param1:MovieClip, param2:Function = null, param3:uint = 0, param4:Number = 0, param5:Number = 0) : void;
      
      function load_PlayMovie(param1:String, param2:String, param3:Function = null) : void;
      
      function loadMovieRes(param1:String, param2:String, param3:Function) : void;
      
      function showTaskGuidTips(param1:String, param2:String, param3:Function, param4:Number = 0, param5:Number = 0, param6:Sprite = null, param7:Boolean = true) : void;
      
      function playComic(param1:MovieClip, param2:Function, param3:int = 0, param4:int = 0, param5:Array = null, param6:* = null) : void;
      
      function load_PlayComic(param1:String, param2:String, param3:Function = null, param4:* = null, param5:Boolean = true) : void;
      
      function showBonusManual(param1:int, param2:Function = null) : void;
      
      function showBonusByTaskKey(param1:String, param2:Function = null) : void;
      
      function showTaskPanel() : void;
      
      function doTaskAction(param1:String) : void;
      
      function addSceneObject(param1:DisplayObjectContainer, param2:*, param3:Number, param4:Number, param5:Function, param6:String = null) : IDispose;
   }
}

