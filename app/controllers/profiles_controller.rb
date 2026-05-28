class ProfilesController < ApplicationController
  before_action :set_user

  def edit
  end

  def update
    if update_name?
      update_name
    elsif update_email?
      update_email
    elsif update_password?
      update_password
    else
      redirect_to edit_profile_path, alert: "No changes detected"
    end
  end

  private

  def set_user
    @user = Current.user
  end

  def update_name?
    params[:user][:name].present? && params[:user][:name] != @user.name
  end

  def update_email?
    params[:user][:email_address].present? && params[:user][:email_address] != @user.email_address
  end

  def update_password?
    params[:user][:password].present?
  end

  def update_name
    if @user.update(name: user_params[:name])
      redirect_to edit_profile_path, notice: "Name updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def update_email
    if @user.update(email_address: user_params[:email_address])
      redirect_to edit_profile_path, notice: "Email updated successfully"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def update_password
    if @user.authenticate(params[:user][:current_password])
      if @user.update(password_params)
        redirect_to edit_profile_path, notice: "Password updated successfully"
      else
        render :edit, status: :unprocessable_entity
      end
    else
      @user.errors.add(:current_password, "is incorrect")
      render :edit, status: :unprocessable_entity
    end
  end

  def user_params
    params.require(:user).permit(:name, :email_address)
  end

  def password_params
    params.require(:user).permit(:password, :password_confirmation)
  end
end
