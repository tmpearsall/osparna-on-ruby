# Gemfile
source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.1.0'

gem 'rails', '~> 7.0.0'
gem 'sprockets-rails', '>= 3.4.0'
gem 'pg', '~> 1.1'
gem 'puma', '~> 5.0'
gem 'importmap-rails'
gem 'turbo-rails'
gem 'stimulus-rails'
gem 'jbuilder'
gem 'redis', '~> 4.0'
gem 'bootsnap', '>= 1.4.4', require: false
gem 'image_processing', '~> 1.2'
gem 'sass-rails'
gem 'bootstrap', '~> 5.2'
gem 'jquery-rails'
gem 'font-awesome-rails'

group :development, :test do
  gem 'debug', platforms: %i[ mri mingw x64_mingw ]
  gem 'rspec-rails'
  gem 'factory_bot_rails'
end

group :development do
  gem 'web-console'
end

# config/routes.rb
Rails.application.routes.draw do
  root 'home#index'
  
  get 'about', to: 'pages#about'
  get 'engage', to: 'pages#engage'
  get 'team', to: 'pages#team'
  get 'contact', to: 'pages#contact'
  post 'contact', to: 'pages#create_contact'
  
  get 'troy-pearsall', to: 'team#troy'
  get 'matt-pearsall', to: 'team#matt'
  
  resources :services, only: [:index, :show]
  resources :case_studies, only: [:index, :show]
end

# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
end

# app/controllers/home_controller.rb
class HomeController < ApplicationController
  def index
    @hero_title = "Decision Intelligence for Investors"
    @hero_subtitle = "Technology Due Diligence by Builders, not Auditors"
  end
end

# app/controllers/pages_controller.rb
class PagesController < ApplicationController
  def about
    @page_title = "About Osparna"
  end
  
  def engage
    @page_title = "Engage with Osparna"
  end
  
  def contact
    @page_title = "Contact Us"
    @contact = Contact.new
  end
  
  def create_contact
    @contact = Contact.new(contact_params)
    
    if @contact.valid?
      ContactMailer.new_inquiry(@contact).deliver_now
      redirect_to contact_path, notice: 'Thank you for your inquiry. We will be in touch soon.'
    else
      @page_title = "Contact Us"
      render :contact
    end
  end
  
  private
  
  def contact_params
    params.require(:contact).permit(:name, :email, :company, :message)
  end
end

# app/controllers/team_controller.rb
class TeamController < ApplicationController
  def index
    @page_title = "Our Team"
    @team_members = [
      {
        name: "Troy M. Pearsall",
        title: "Co-Founder & CTO",
        bio: "Prior to co-founding Osparna, Troy was most recently CIO of IQT where he oversaw the development of their due diligence platforms.",
        slug: "troy-pearsall"
      },
      {
        name: "Matt Pearsall",
        title: "Co-Founder & CEO", 
        bio: "Prior to co-founding Osparna, Matt was President of LMN Solutions, a defense contractor, growing it from $0 to multi-million dollar revenue.",
        slug: "matt-pearsall"
      }
    ]
  end
  
  def troy
    @page_title = "Troy M. Pearsall"
    @member = {
      name: "Troy M. Pearsall",
      title: "Co-Founder & CTO",
      bio: "Prior to co-founding Osparna, Troy was most recently CIO of IQT where he oversaw the development of their due diligence platforms. During his tenure at IQT, Troy served in various executive roles responsible for IQT's technology diligence and evaluation process. Previously, he led the Business Intelligence and Analytics team at GSI Commerce, Inc. Troy has held a variety of leadership and technical roles in the software, defense contracting, and strategic communications industries."
    }
  end
  
  def matt
    @page_title = "Matt Pearsall"
    @member = {
      name: "Matt Pearsall", 
      title: "Co-Founder & CEO",
      bio: "Prior to co-founding Osparna, Matt was President of LMN Solutions, a defense contractor, growing it from $0 to multi-million dollar revenue. Matt brings extensive experience in strategic planning, business development, and operational excellence to technology due diligence engagements."
    }
  end
end

# app/controllers/services_controller.rb
class ServicesController < ApplicationController
  def index
    @page_title = "Our Services"
    @services = [
      {
        id: 1,
        title: "Technology Due Diligence",
        description: "Comprehensive technical assessment of target companies",
        details: "Our technology due diligence process evaluates the technical assets, capabilities, and risks of potential investments."
      },
      {
        id: 2,
        title: "Team Assessment",
        description: "Evaluation of technical teams and leadership",
        details: "We assess the strength and capabilities of technical teams to support investment decisions."
      },
      {
        id: 3,
        title: "Market Analysis",
        description: "Competitive intelligence and market positioning",
        details: "Deep market research to understand competitive landscape and positioning opportunities."
      }
    ]
  end
  
  def show
    @service = services_data.find { |s| s[:id] == params[:id].to_i }
    @page_title = @service[:title] if @service
  end
  
  private
  
  def services_data
    [
      {
        id: 1,
        title: "Technology Due Diligence",
        description: "Comprehensive technical assessment of target companies",
        details: "Our technology due diligence process evaluates the technical assets, capabilities, and risks of potential investments."
      },
      {
        id: 2,
        title: "Team Assessment", 
        description: "Evaluation of technical teams and leadership",
        details: "We assess the strength and capabilities of technical teams to support investment decisions."
      },
      {
        id: 3,
        title: "Market Analysis",
        description: "Competitive intelligence and market positioning", 
        details: "Deep market research to understand competitive landscape and positioning opportunities."
      }
    ]
  end
end

# app/models/contact.rb
class Contact
  include ActiveModel::Model
  include ActiveModel::Attributes
  include ActiveModel::Validations
  
  attribute :name, :string
  attribute :email, :string
  attribute :company, :string
  attribute :message, :string
  
  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :message, presence: true
end

# app/mailers/application_mailer.rb
class ApplicationMailer < ActionMailer::Base
  default from: 'noreply@osparna.com'
  layout 'mailer'
end

# app/mailers/contact_mailer.rb
class ContactMailer < ApplicationMailer
  def new_inquiry(contact)
    @contact = contact
    mail(to: 'info@osparna.com', subject: 'New Contact Inquiry')
  end
end

# app/views/layouts/application.html.erb
<!DOCTYPE html>
<html>
  <head>
    <title>Osparna - <%= @page_title || 'Decision Intelligence for Investors' %></title>
    <meta name="description" content="Osparna is a Technology Due Diligence firm founded by Builders, not Auditors. We provide decision intelligence for investors.">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
      <div class="container">
        <%= link_to "Osparna", root_path, class: "navbar-brand fw-bold" %>
        
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
          <span class="navbar-toggler-icon"></span>
        </button>
        
        <div class="collapse navbar-collapse" id="navbarNav">
          <ul class="navbar-nav ms-auto">
            <li class="nav-item">
              <%= link_to "Home", root_path, class: "nav-link" %>
            </li>
            <li class="nav-item">
              <%= link_to "About", about_path, class: "nav-link" %>
            </li>
            <li class="nav-item">
              <%= link_to "Services", services_path, class: "nav-link" %>
            </li>
            <li class="nav-item">
              <%= link_to "Team", team_path, class: "nav-link" %>
            </li>
            <li class="nav-item">
              <%= link_to "Engage", engage_path, class: "nav-link" %>
            </li>
            <li class="nav-item">
              <%= link_to "Contact", contact_path, class: "nav-link" %>
            </li>
          </ul>
        </div>
      </div>
    </nav>

    <main>
      <% if notice %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
          <%= notice %>
          <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
      <% end %>
      
      <% if alert %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
          <%= alert %>
          <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
      <% end %>
      
      <%= yield %>
    </main>

    <footer class="bg-dark text-light py-5 mt-5">
      <div class="container">
        <div class="row">
          <div class="col-md-6">
            <h5>Osparna</h5>
            <p>Decision Intelligence for Investors</p>
            <p>Founded by Builders, not Auditors</p>
          </div>
          <div class="col-md-6">
            <h6>Contact</h6>
            <p>Reston, Virginia</p>
            <p>Email: info@osparna.com</p>
          </div>
        </div>
        <hr class="my-4">
        <div class="text-center">
          <p>&copy; <%= Date.current.year %> Osparna. All rights reserved.</p>
        </div>
      </div>
    </footer>
  </body>
</html>

# app/views/home/index.html.erb
<section class="hero-section bg-primary text-white py-5">
  <div class="container">
    <div class="row align-items-center min-vh-50">
      <div class="col-lg-8">
        <h1 class="display-4 fw-bold mb-4"><%= @hero_title %></h1>
        <p class="lead mb-4"><%= @hero_subtitle %></p>
        <p class="fs-5 mb-4">
          Osparna is a new kind of Technology Due Diligence firm. It was founded by Builders, not Auditors 
          and borne out of our experience at one of the highest transaction strategic investment firms. 
          We know what to look for because we've seen, evaluated, and explained it.
        </p>
        <p class="mb-4">
          Our background as builders allows us to establish a quick rapport with the team at a potential 
          portfolio company. Having informed, and made, investment decisions we are able to communicate 
          clearly and succinctly with clients. In short, we live in both worlds and move fluently between them.
        </p>
        <%= link_to "Engage Osparna", engage_path, class: "btn btn-light btn-lg me-3" %>
        <%= link_to "Learn More", about_path, class: "btn btn-outline-light btn-lg" %>
      </div>
    </div>
  </div>
</section>

<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto text-center">
        <h2 class="display-5 mb-4">Why Choose Osparna?</h2>
        <p class="lead">
          We bring a unique perspective to technology due diligence, combining deep technical expertise 
          with real-world investment experience.
        </p>
      </div>
    </div>
    
    <div class="row g-4 mt-4">
      <div class="col-md-4">
        <div class="text-center">
          <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px;">
            <i class="fas fa-code fa-2x"></i>
          </div>
          <h4 class="mt-3">Built by Builders</h4>
          <p>Our team consists of experienced technologists who have built and scaled technology companies.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="text-center">
          <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px;">
            <i class="fas fa-chart-line fa-2x"></i>
          </div>
          <h4 class="mt-3">Investment Experience</h4>
          <p>We understand both sides of the table, having made investment decisions and been evaluated by investors.</p>
        </div>
      </div>
      <div class="col-md-4">
        <div class="text-center">
          <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px;">
            <i class="fas fa-handshake fa-2x"></i>
          </div>
          <h4 class="mt-3">Rapid Rapport</h4>
          <p>Our technical background allows us to quickly connect with and assess target company teams.</p>
        </div>
      </div>
    </div>
  </div>
</section>

<section class="bg-light py-5">
  <div class="container">
    <div class="row align-items-center">
      <div class="col-lg-6">
        <h2 class="display-6 mb-4">Our Approach</h2>
        <p class="lead mb-4">
          Every due diligence engagement is unique, thus Osparna begins with a deep understanding 
          of the client's objectives, their questions and concerns.
        </p>
        <p class="mb-4">
          That input is overlaid with Osparna's experience across multiple market segments. 
          Market Research is core to an Osparna engagement allowing the client to place the 
          potential deal in context not just with its peers but alternatives in adjacent markets.
        </p>
        <%= link_to "Learn About Our Process", engage_path, class: "btn btn-primary" %>
      </div>
      <div class="col-lg-6">
        <div class="bg-white p-4 rounded shadow">
          <h5>Our Process</h5>
          <ul class="list-unstyled">
            <li class="mb-2">
              <i class="fas fa-check text-primary me-2"></i>
              Understanding client objectives
            </li>
            <li class="mb-2">
              <i class="fas fa-check text-primary me-2"></i>
              Market research and analysis
            </li>
            <li class="mb-2">
              <i class="fas fa-check text-primary me-2"></i>
              Technical team assessment
            </li>
            <li class="mb-2">
              <i class="fas fa-check text-primary me-2"></i>
              Technology evaluation
            </li>
            <li class="mb-2">
              <i class="fas fa-check text-primary me-2"></i>
              Clear, actionable recommendations
            </li>
          </ul>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/pages/about.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto">
        <h1 class="display-5 mb-4">About Osparna</h1>
        <p class="lead">
          Osparna is a technology due diligence firm that brings a unique perspective to investment decision-making.
        </p>
        
        <h2 class="h3 mt-5 mb-3">Our Story</h2>
        <p>
          Founded by experienced technologists and investors, Osparna was created to fill a critical gap in the 
          due diligence market. Traditional due diligence firms often approach technology assessment from an 
          audit perspective, but we believe the best insights come from those who have actually built and scaled 
          technology companies.
        </p>
        
        <p>
          Our founders bring experience from one of the highest transaction strategic investment firms, giving 
          us unique insight into what investors need to know and how to communicate technical concepts in ways 
          that drive investment decisions.
        </p>
        
        <h2 class="h3 mt-5 mb-3">Our Approach</h2>
        <p>
          We live in both worlds - the technical world of software development and system architecture, and 
          the business world of investment decisions and portfolio management. This dual perspective allows 
          us to:
        </p>
        
        <ul>
          <li>Quickly establish rapport with technical teams</li>
          <li>Ask the right questions during assessments</li>
          <li>Identify both opportunities and risks</li>
          <li>Communicate findings clearly to investment professionals</li>
        </ul>
        
        <h2 class="h3 mt-5 mb-3">Why It Matters</h2>
        <p>
          In today's market, technology is often the primary value driver for investment opportunities. 
          Understanding not just what a company has built, but how they built it, who built it, and 
          what they're capable of building next is critical to making informed investment decisions.
        </p>
        
        <p>
          Osparna provides the technical expertise to evaluate these factors while maintaining the business 
          perspective needed to translate technical findings into investment insights.
        </p>
        
        <div class="text-center mt-5">
          <%= link_to "Meet Our Team", team_path, class: "btn btn-primary me-3" %>
          <%= link_to "Engage With Us", engage_path, class: "btn btn-outline-primary" %>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/pages/engage.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto">
        <h1 class="display-5 mb-4">Engage with Osparna</h1>
        <p class="lead">
          Every due diligence engagement is unique, thus Osparna begins with a deep understanding 
          of the client's objectives, their questions and concerns.
        </p>
        
        <h2 class="h3 mt-5 mb-3">Our Process</h2>
        
        <div class="row g-4">
          <div class="col-md-6">
            <div class="border-start border-primary border-4 ps-4">
              <h4>1. Understanding Your Needs</h4>
              <p>
                We start every engagement by understanding your specific objectives, concerns, 
                and decision criteria. This ensures our assessment focuses on what matters most to your investment decision.
              </p>
            </div>
          </div>
          
          <div class="col-md-6">
            <div class="border-start border-primary border-4 ps-4">
              <h4>2. Market Context</h4>
              <p>
                Our experience across multiple market segments allows us to place potential deals 
                in context with peers and alternatives in adjacent markets.
              </p>
            </div>
          </div>
          
          <div class="col-md-6">
            <div class="border-start border-primary border-4 ps-4">
              <h4>3. Market Research</h4>
              <p>
                Market research is core to an Osparna engagement, helping you understand the 
                competitive landscape, technical approaches, and market positioning.
              </p>
            </div>
          </div>
          
          <div class="col-md-6">
            <div class="border-start border-primary border-4 ps-4">
              <h4>4. Team Assessment</h4>
              <p>
                There's no substitute for meeting with the people. We assess technical teams, 
                leadership capabilities, and organizational strength.
              </p>
            </div>
          </div>
        </div>
        
        <h2 class="h3 mt-5 mb-3">What We Evaluate</h2>
        
        <div class="row g-4 mt-3">
          <div class="col-lg-4">
            <div class="text-center p-4 bg-light rounded">
              <i class="fas fa-cogs fa-3x text-primary mb-3"></i>
              <h5>Technology Stack</h5>
              <p>Architecture, scalability, security, and technical debt assessment</p>
            </div>
          </div>
          
          <div class="col-lg-4">
            <div class="text-center p-4 bg-light rounded">
              <i class="fas fa-users fa-3x text-primary mb-3"></i>
              <h5>Team Capabilities</h5>
              <p>Technical leadership, development processes, and team scalability</p>
            </div>
          </div>
          
          <div class="col-lg-4">
            <div class="text-center p-4 bg-light rounded">
              <i class="fas fa-chart-bar fa-3x text-primary mb-3"></i>
              <h5>Market Position</h5>
              <p>Competitive analysis, differentiation, and growth opportunities</p>
            </div>
          </div>
        </div>
        
        <h2 class="h3 mt-5 mb-3">Engagement Models</h2>
        
        <p>We offer flexible engagement models to meet your specific needs:</p>
        
        <ul>
          <li><strong>Full Due Diligence:</strong> Comprehensive assessment for major investment decisions</li>
          <li><strong>Focused Assessment:</strong> Targeted evaluation of specific technical or market questions</li>
          <li><strong>Advisory Services:</strong> Ongoing technical advisory for portfolio companies</li>
          <li><strong>Market Intelligence:</strong> Regular competitive and market analysis</li>
        </ul>
        
        <div class="bg-primary text-white p-4 rounded mt-5">
          <h3 class="mb-3">Ready to Get Started?</h3>
          <p class="mb-3">
            Contact us to discuss your due diligence needs and how Osparna can help you make better investment decisions.
          </p>
          <%= link_to "Contact Us Today", contact_path, class: "btn btn-light" %>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/pages/contact.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto">
        <h1 class="display-5 mb-4">Contact Osparna</h1>
        <p class="lead">
          Ready to discuss your technology due diligence needs? Get in touch with our team.
        </p>
        
        <div class="row g-4 mt-4">
          <div class="col-md-6">
            <%= form_with model: @contact, url: contact_path, local: true, class: "needs-validation", novalidate: true do |form| %>
              <div class="mb-3">
                <%= form.label :name, class: "form-label" %>
                <%= form.text_field :name, class: "form-control", required: true %>
                <div class="invalid-feedback">
                  Please provide your name.
                </div>
              </div>
              
              <div class="mb-3">
                <%= form.label :email, "Email Address", class: "form-label" %>
                <%= form.email_field :email, class: "form-control", required: true %>
                <div class="invalid-feedback">
                  Please provide a valid email address.
                </div>
              </div>
              
              <div class="mb-3">
                <%= form.label :company, class: "form-label" %>
                <%= form.text_field :company, class: "form-control" %>
              </div>
              
              <div class="mb-3">
                <%= form.label :message, class: "form-label" %>
                <%= form.text_area :message, rows: 5, class: "form-control", required: true %>
                <div class="invalid-feedback">
                  Please provide a message.
                </div>
              </div>
              
              <%= form.submit "Send Message", class: "btn btn-primary" %>
            <% end %>
          </div>
          
          <div class="col-md-6">
            <div class="bg-light p-4 rounded">
              <h4 class="mb-4">Get in Touch</h4>
              
              <div class="mb-3">
                <h6><i class="fas fa-map-marker-alt text-primary me-2"></i>Location</h6>
                <p>Reston, Virginia</p>
              </div>
              
              <div class="mb-3">
                <h6><i class="fas fa-envelope text-primary me-2"></i>Email</h6>
                <p>info@osparna.com</p>
              </div>
              
              <div class="mb-3">
                <h6><i class="fas fa-clock text-primary me-2"></i>Response Time</h6>
                <p>We typically respond within 24 hours during business days.</p>
              </div>
              
              <hr>
              
              <h6>What to Include in Your Message</h6>
              <ul class="small">
                <li>Brief description of your investment opportunity</li>
                <li>Specific technical concerns or questions</li>
                <li>Timeline for decision-making</li>
                <li>Preferred engagement model</li>
              </ul>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/team/index.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto text-center">
        <h1 class="display-5 mb-4">Our Team</h1>
        <p class="lead">
          Meet the founders who bring together technical expertise and investment experience.
        </p>
      </div>
    </div>
    
    <div class="row g-4 mt-4">
      <% @team_members.each do |member| %>
        <div class="col-lg-6">
          <div class="card h-100">
            <div class="card-body text-center p-4">
              <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center mb-3" style="width: 100px; height: 100px;">
                <i class="fas fa-user fa-3x"></i>
              </div>
              <h4 class="card-title"><%= member[:name] %></h4>
              <p class="text-muted mb-3"><%= member[:title] %></p>
              <p class="card-text"><%= member[:bio] %></p>
              <%= link_to "Learn More", send("#{member[:slug].gsub('-', '_')}_path"), class: "btn btn-primary" %>
            </div>
          </div>
        </div>
      <% end %>
    </div>
  </div>
</section>

# app/views/team/troy.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto">
        <div class="text-center mb-5">
          <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center mb-3" style="width: 150px; height: 150px;">
            <i class="fas fa-user fa-4x"></i>
          </div>
          <h1 class="display-6"><%= @member[:name] %></h1>
          <p class="lead text-muted"><%= @member[:title] %></p>
        </div>
        
        <div class="prose">
          <p class="lead">
            <%= @member[:bio] %>
          </p>
          
          <h2 class="h3 mt-5 mb-3">Background</h2>
          <p>
            Troy brings extensive experience in technology leadership and investment decision-making to Osparna. 
            His unique background spans both the technical and investment sides of the technology industry.
          </p>
          
          <h3 class="h4 mt-4 mb-3">IQT Experience</h3>
          <p>
            At IQT (In-Q-Tel), Troy served as CIO where he oversaw the development of their due diligence platforms. 
            During his tenure, he served in various executive roles responsible for IQT's technology diligence and 
            evaluation process. This experience gave him deep insight into what investors need to know about 
            technology companies and how to assess technical capabilities effectively.
          </p>
          
          <h3 class="h4 mt-4 mb-3">Prior Experience</h3>
          <p>
            Previously, Troy led the Business Intelligence and Analytics team at GSI Commerce, Inc., where he 
            gained valuable experience in scaling technology solutions for enterprise clients. Throughout his career, 
            he has held a variety of leadership and technical roles in the software, defense contracting, and 
            strategic communications industries.
          </p>
          
          <h3 class="h4 mt-4 mb-3">Expertise</h3>
          <ul>
            <li>Technology due diligence and evaluation</li>
            <li>Enterprise software architecture</li>
            <li>Business intelligence and analytics</li>
            <li>Strategic technology planning</li>
            <li>Team leadership and development</li>
          </ul>
        </div>
        
        <div class="text-center mt-5">
          <%= link_to "Back to Team", team_path, class: "btn btn-outline-primary me-3" %>
          <%= link_to "Contact Us", contact_path, class: "btn btn-primary" %>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/team/matt.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto">
        <div class="text-center mb-5">
          <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center mb-3" style="width: 150px; height: 150px;">
            <i class="fas fa-user fa-4x"></i>
          </div>
          <h1 class="display-6"><%= @member[:name] %></h1>
          <p class="lead text-muted"><%= @member[:title] %></p>
        </div>
        
        <div class="prose">
          <p class="lead">
            <%= @member[:bio] %>
          </p>
          
          <h2 class="h3 mt-5 mb-3">Background</h2>
          <p>
            Matt brings a unique combination of entrepreneurial experience and strategic business development 
            expertise to Osparna's technology due diligence practice. His track record of building and scaling 
            companies provides valuable insight into what makes technology businesses successful.
          </p>
          
          <h3 class="h4 mt-4 mb-3">LMN Solutions</h3>
          <p>
            As President of LMN Solutions, Matt demonstrated his ability to build and scale technology-focused 
            defense contracting businesses. Under his leadership, the company grew from startup to a 
            multi-million dollar revenue operation, giving him firsthand experience in the challenges and 
            opportunities that growing technology companies face.
          </p>
          
          <h3 class="h4 mt-4 mb-3">Strategic Expertise</h3>
          <p>
            Matt's experience spans strategic planning, business development, and operational excellence. 
            This background allows him to assess not just the technical aspects of potential investments, 
            but also the business strategy, market positioning, and execution capabilities that drive success.
          </p>
          
          <h3 class="h4 mt-4 mb-3">Core Competencies</h3>
          <ul>
            <li>Strategic planning and business development</li>
            <li>Operational excellence and scaling</li>
            <li>Defense contracting and government markets</li>
            <li>Technology business models</li>
            <li>Investment strategy and evaluation</li>
          </ul>
          
          <h3 class="h4 mt-4 mb-3">Investment Perspective</h3>
          <p>
            Having been on both sides of the investment equation - as an entrepreneur seeking funding and 
            as someone evaluating investment opportunities - Matt brings a balanced perspective to due 
            diligence engagements. He understands what investors need to know and how to communicate 
            technical and business insights effectively.
          </p>
        </div>
        
        <div class="text-center mt-5">
          <%= link_to "Back to Team", team_path, class: "btn btn-outline-primary me-3" %>
          <%= link_to "Contact Us", contact_path, class: "btn btn-primary" %>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/services/index.html.erb
<section class="py-5">
  <div class="container">
    <div class="row">
      <div class="col-lg-8 mx-auto text-center">
        <h1 class="display-5 mb-4">Our Services</h1>
        <p class="lead">
          Osparna provides comprehensive technology due diligence services tailored to the needs of investors 
          and their portfolio companies.
        </p>
      </div>
    </div>
    
    <div class="row g-4 mt-4">
      <% @services.each do |service| %>
        <div class="col-lg-4">
          <div class="card h-100">
            <div class="card-body">
              <div class="text-center mb-3">
                <div class="bg-primary text-white rounded-circle d-inline-flex align-items-center justify-content-center" style="width: 80px; height: 80px;">
                  <i class="fas fa-cogs fa-2x"></i>
                </div>
              </div>
              <h4 class="card-title text-center"><%= service[:title] %></h4>
              <p class="card-text"><%= service[:description] %></p>
              <p class="text-muted small"><%= service[:details] %></p>
            </div>
            <div class="card-footer bg-transparent border-0 text-center">
              <%= link_to "Learn More", service_path(service[:id]), class: "btn btn-outline-primary" %>
            </div>
          </div>
        </div>
      <% end %>
    </div>
    
    <div class="row mt-5">
      <div class="col-lg-8 mx-auto">
        <div class="bg-light p-4 rounded">
          <h3 class="mb-3">Our Approach</h3>
          <p>
            Every engagement begins with understanding your specific objectives and concerns. We then apply 
            our experience across multiple market segments to provide context and insights that go beyond 
            traditional due diligence.
          </p>
          
          <h4 class="h5 mt-4 mb-3">What Sets Us Apart</h4>
          <div class="row g-3">
            <div class="col-md-6">
              <div class="d-flex">
                <i class="fas fa-check-circle text-primary me-2 mt-1"></i>
                <div>
                  <strong>Builder's Perspective:</strong> We've built and scaled technology companies ourselves
                </div>
              </div>
            </div>
            <div class="col-md-6">
              <div class="d-flex">
                <i class="fas fa-check-circle text-primary me-2 mt-1"></i>
                <div>
                  <strong>Investment Experience:</strong> We understand both sides of investment decisions
                </div>
              </div>
            </div>
            <div class="col-md-6">
              <div class="d-flex">
                <i class="fas fa-check-circle text-primary me-2 mt-1"></i>
                <div>
                  <strong>Market Context:</strong> We place opportunities in broader market context
                </div>
              </div>
            </div>
            <div class="col-md-6">
              <div class="d-flex">
                <i class="fas fa-check-circle text-primary me-2 mt-1"></i>
                <div>
                  <strong>Clear Communication:</strong> We translate technical concepts for investment decisions
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</section>

# app/views/services/show.html.erb
<% if @service %>
  <section class="py-5">
    <div class="container">
      <div class="row">
        <div class="col-lg-8 mx-auto">
          <h1 class="display-6 mb-4"><%= @service[:title] %></h1>
          <p class="lead"><%= @service[:description] %></p>
          <p><%= @service[:details] %></p>
          
          <div class="mt-5">
            <%= link_to "Back to Services", services_path, class: "btn btn-outline-primary me-3" %>
            <%= link_to "Contact Us", contact_path, class: "btn btn-primary" %>
          </div>
        </div>
      </div>
    </div>
  </section>
<% else %>
  <section class="py-5">
    <div class="container">
      <div class="row">
        <div class="col-lg-8 mx-auto text-center">
          <h1 class="display-6 mb-4">Service Not Found</h1>
          <p class="lead">The service you're looking for doesn't exist.</p>
          <%= link_to "View All Services", services_path, class: "btn btn-primary" %>
        </div>
      </div>
    </div>
  </section>
<% end %>

# app/assets/stylesheets/application.scss
// Import Bootstrap
@import "bootstrap";

// Custom variables
$primary-color: #0056b3;
$secondary-color: #6c757d;
$light-color: #f8f9fa;
$dark-color: #343a40;

// Custom styles
body {
  font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
  line-height: 1.6;
}

.hero-section {
  min-height: 70vh;
  display: flex;
  align-items: center;
}

.min-vh-50 {
  min-height: 50vh;
}

// Navbar customization
.navbar-brand {
  font-size: 1.5rem;
  letter-spacing: -0.5px;
}

// Card hover effects
.card {
  transition: transform 0.2s ease-in-out, box-shadow 0.2s ease-in-out;
  
  &:hover {
    transform: translateY(-5px);
    box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
  }
}

// Button styles
.btn {
  border-radius: 0.375rem;
  font-weight: 500;
  padding: 0.5rem 1.5rem;
  transition: all 0.2s ease-in-out;
}

// Footer styles
footer {
  margin-top: auto;
}

// Form styles
.form-control:focus {
  border-color: $primary-color;
  box-shadow: 0 0 0 0.2rem rgba(0, 86, 179, 0.25);
}

// Prose styles for long-form content
.prose {
  p {
    margin-bottom: 1.25rem;
  }
  
  h2, h3, h4 {
    color: $dark-color;
    font-weight: 600;
  }
  
  ul {
    padding-left: 1.5rem;
    
    li {
      margin-bottom: 0.5rem;
    }
  }
}

// Responsive adjustments
@media (max-width: 768px) {
  .hero-section {
    min-height: 60vh;
    text-align: center;
    
    .btn {
      display: block;
      width: 100%;
      margin-bottom: 1rem;
    }
  }
  
  .display-4 {
    font-size: 2.5rem;
  }
}

# config/application.rb
require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module OsparnaApp
  class Application < Rails::Application
    config.load_defaults 7.0
    
    # Configuration for the application
    config.time_zone = 'Eastern Time (US & Canada)'
    
    # Action Mailer configuration
    config.action_mailer.default_url_options = { host: 'localhost', port: 3000 }
    config.action_mailer.delivery_method = :smtp
    config.action_mailer.smtp_settings = {
      address: 'smtp.gmail.com',
      port: 587,
      domain: 'osparna.com',
      user_name: ENV['SMTP_USERNAME'],
      password: ENV['SMTP_PASSWORD'],
      authentication: 'plain',
      enable_starttls_auto: true
    }
  end
end

# config/database.yml
default: &default
  adapter: postgresql
  encoding: unicode
  pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>

development:
  <<: *default
  database: osparna_development

test:
  <<: *default
  database: osparna_test

production:
  <<: *default
  database: osparna_production
  username: osparna
  password: <%= ENV['OSPARNA_DATABASE_PASSWORD'] %>

# db/migrate/20231201000001_create_contacts.rb
class CreateContacts < ActiveRecord::Migration[7.0]
  def change
    create_table :contacts do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :company
      t.text :message, null: false
      t.timestamps
    end
    
    add_index :contacts, :email
    add_index :contacts, :created_at
  end
end

# app/views/layouts/mailer.html.erb
<!DOCTYPE html>
<html>
  <head>
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <style>
      body { font-family: Arial, sans-serif; }
      .container { max-width: 600px; margin: 0 auto; padding: 20px; }
    </style>
  </head>
  <body>
    <div class="container">
      <%= yield %>
    </div>
  </body>
</html>

# app/views/contact_mailer/new_inquiry.html.erb
<h2>New Contact Inquiry</h2>

<p><strong>Name:</strong> <%= @contact.name %></p>
<p><strong>Email:</strong> <%= @contact.email %></p>
<% if @contact.company.present? %>
  <p><strong>Company:</strong> <%= @contact.company %></p>
<% end %>

<p><strong>Message:</strong></p>
<p><%= simple_format(@contact.message) %></p>

# README.md
# Osparna Rails Application

This Rails application replicates the Osparna website (osparna.com), a technology due diligence firm.

## Features

- **Homepage**: Hero section with company overview and value propositions
- **About Page**: Detailed company story and approach
- **Team Pages**: Individual profiles for founders Troy and Matt Pearsall
- **Services**: Technology due diligence services overview
- **Engage Page**: Process and engagement models explanation
- **Contact Form**: Working contact form with email notifications
- **Responsive Design**: Bootstrap-based responsive layout
- **Professional Styling**: Clean, modern design matching the original

## Setup Instructions

1. **Prerequisites**:
   - Ruby 3.1.0
   - PostgreSQL
   - Node.js and Yarn

2. **Installation**:
   ```bash
   bundle install
   rails db:create
   rails db:migrate
   yarn install
   ```

3. **Environment Variables**:
   Create a `.env` file with:
   ```
   SMTP_USERNAME=your_smtp_username
   SMTP_PASSWORD=your_smtp_password
   ```

4. **Run the Application**:
   ```bash
   rails server
   ```

## Key Components

- **Models**: Contact model for form submissions
- **Controllers**: Home, Pages, Team, Services controllers
- **Views**: Complete view templates with Bootstrap styling
- **Mailers**: Contact form email notifications
- **Routes**: RESTful routes matching original site structure

## Deployment

This application is ready for deployment on platforms like Heroku, Railway, or any Rails-compatible hosting service. Make sure to:

1. Set environment variables for SMTP configuration
2. Configure production database
3. Precompile assets
4. Set up domain and SSL certificate

The application maintains the professional appearance and functionality of the original Osparna website while providing a solid foundation for future enhancements.