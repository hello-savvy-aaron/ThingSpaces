module Admin
  class DeploymentsController < ApplicationController
    include AdminAuthorization

    def index
      @deployments = Deployment.order(deployed_at: :desc)
    end
  end
end
