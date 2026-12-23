// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene
{
   import flash.system.ApplicationDomain;
   import mmo.common.loop.LoopIconUtil;
   import mmo.loader.SceneDomain;
   
   public class SceneInfo extends RoomInfo
   {
      
      public var locationName:String;
      
      public var scene:SceneBase;
      
      public var inHouse:Boolean = false;
      
      public var inMyHouse:Boolean = false;
      
      public var inFarm:Boolean = false;
      
      public var inMyFarm:Boolean = false;
      
      public var inFamily:Boolean = false;
      
      public var inMyFamily:Boolean = false;
      
      public var sceneName:String;
      
      public var sceneId:int;
      
      public var sceneSwf:String;
      
      public var sceneResCls:String;
      
      public var sceneDesc:String;
      
      public var properties:Object = {};
      
      public var isFB:Boolean = false;
      
      private var domain:ApplicationDomain = null;
      
      public var leaveSceneNeedValidate:Boolean = false;
      
      public var objExtInfo:Object = null;
      
      public function SceneInfo()
      {
         super();
      }
      
      public function get applicationDomain() : ApplicationDomain
      {
         if(this.domain == null)
         {
            this.domain = new ApplicationDomain(ApplicationDomain.currentDomain);
         }
         return this.domain;
      }
      
      public function dispose() : void
      {
         this.properties = null;
         this.domain = null;
         this.scene = null;
         SceneDomain.release();
         LoopIconUtil.releaseAllPlayer();
      }
   }
}

