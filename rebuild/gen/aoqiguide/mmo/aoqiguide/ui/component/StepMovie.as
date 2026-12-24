// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui.component
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.scheduler.ResScheduler;
   
   public class StepMovie
   {
      
      private var filePath:String;
      
      private var clsName:String;
      
      private var position:Point;
      
      private var callback:Function;
      
      public function StepMovie(param1:String, param2:String, param3:Point)
      {
         super();
         this.filePath = param1;
         this.clsName = param2;
         this.position = param3;
      }
      
      public function show(param1:Function) : void
      {
         this.callback = param1;
         ProgressFullSprite.show();
         ResScheduler.getResource(this.filePath,this.onGetMovieRes,this.clsName);
      }
      
      private function onGetMovieRes(param1:MovieClip) : void
      {
         ProgressFullSprite.close();
         var _loc2_:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
         _loc2_.playMovie(param1,this.callback,this.position.x,this.position.y,true);
      }
   }
}

